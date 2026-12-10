using System.Net.Http.Json;
using System.Text.Json;
using FoodRescue.DTOs;
using FoodRescue.Data;
using Microsoft.EntityFrameworkCore;

namespace FoodRescue.Services;

public class PredictionService(HttpClient http) : IPredictionService
{
    public async Task<PredictionDto> PredictSurplusAsync(PredictSurplusRequest r)
    {
        var payload = new
        {
            quantity_produced = r.QuantityProduced,
            source_type = r.SourceType,
            category = r.Category,
            shelf_life_hours = r.ShelfLifeHours,
            temperature = r.Temperature,
            month = r.Month ?? DateTime.Now.Month
        };
        var res = await http.PostAsJsonAsync("/predict", payload);
        res.EnsureSuccessStatusCode();
        return (await res.Content.ReadFromJsonAsync<PredictionDto>())!;
    }
}

public class RecommendationService(HttpClient http, FoodRescueContext db, ILogger<RecommendationService> logger)
    : IRecommendationService
{
    private sealed record CharityInput(int Id, string Name, double Lat, double Lng, int Demand, int Capacity);

    public async Task<List<CharityScoreDto>> GetRankedCharitiesAsync(int donationId)
    {
        var d = await db.Donations.AsNoTracking()
            .Where(x => x.Id == donationId)
            .Select(x => new
            {
                x.Quantity,
                x.FoodCategory,
                x.ExpiryTime,
                Lat = x.Restaurant.Latitude,
                Lng = x.Restaurant.Longitude
            })
            .FirstOrDefaultAsync();

        if (d is null || d.Lat is null || d.Lng is null) return [];

        // Person 3 بترفض time_left_min أقل من أو يساوي 0
        var minutesLeft = (d.ExpiryTime - DateTime.Now).TotalMinutes;
        if (minutesLeft <= 0) return [];

        var rows = await db.Charities.AsNoTracking()
            .Where(c => c.Latitude != null && c.Longitude != null)
            .Select(c => new { c.Id, c.Name, c.Latitude, c.Longitude, c.CurrentDemand, c.Capacity })
            .ToListAsync();

        var charities = rows
            .Select(c => new CharityInput(c.Id, c.Name, (double)c.Latitude!.Value, (double)c.Longitude!.Value,
                c.CurrentDemand, c.Capacity))
            .ToList();

        var donationLat = (double)d.Lat.Value;
        var donationLng = (double)d.Lng.Value;

        var payload = new
        {
            donation = new
            {
                lat = donationLat,
                lng = donationLng,
                meals = d.Quantity,
                time_left_min = minutesLeft,
                food_category = d.FoodCategory
            },
            charities = charities.Select(c => new
            {
                charity_id = c.Id,
                name = c.Name,
                lat = c.Lat,
                lng = c.Lng,
                demand = c.Demand,
                capacity = c.Capacity
            }).ToList(),
            top_n = 3
        };

        try
        {
            var res = await http.PostAsJsonAsync("/api/recommend", payload);
            res.EnsureSuccessStatusCode();

            var body = await res.Content.ReadFromJsonAsync<RecommendResponse>();
            return body?.Recommendations
                .OrderBy(r => r.Rank)
                .Select(r => new CharityScoreDto
                {
                    CharityId = r.CharityId,
                    CharityName = r.Name,
                    Score = r.Score,
                    DistanceKm = r.DistanceKm,
                    TravelMinEstimated = r.TravelMinEstimated,
                    Rank = r.Rank,
                    Factors = r.Factors,
                    Source = "ai"
                })
                .ToList() ?? [];
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException or JsonException)
        {
            // خدمة P3 واقعة أو اتأخرت: نرتب محليًا بنفس الأوزان، عشان الـ Backend ما يقعش وقت العرض
            logger.LogWarning(ex, "Recommendation service failed, using local fallback ranking");
            return Fallback(donationLat, donationLng, d.Quantity, minutesLeft, charities);
        }
    }

    // Weighted scoring بسيط: 0.3 مسافة + 0.3 احتياج + 0.2 سعة + 0.2 وقت
    private static List<CharityScoreDto> Fallback(
        double lat, double lng, int meals, double minutesLeft, List<CharityInput> charities)
    {
        var mealsSafe = Math.Max(meals, 1);

        var ranked = charities
            .Select(c =>
            {
                var km = GeoMath.DistanceKm(lat, lng, c.Lat, c.Lng);
                var travelMin = km / 30.0 * 60.0;

                var distance = 1.0 / (1.0 + km / 10.0);
                var demand = Math.Min(1.0, c.Demand / (double)mealsSafe);
                var capacity = Math.Min(1.0, c.Capacity / (double)mealsSafe);
                var time = travelMin >= minutesLeft ? 0.0 : Math.Min(1.0, (minutesLeft - travelMin) / minutesLeft);
                var score = 0.3 * distance + 0.3 * demand + 0.2 * capacity + 0.2 * time;

                return new CharityScoreDto
                {
                    CharityId = c.Id,
                    CharityName = c.Name,
                    Score = Math.Round(score, 4),
                    DistanceKm = Math.Round(km, 2),
                    TravelMinEstimated = Math.Round(travelMin, 1),
                    Factors = new CharityFactorsDto
                    {
                        Distance = Math.Round(distance, 4),
                        Demand = Math.Round(demand, 4),
                        Capacity = Math.Round(capacity, 4),
                        Time = Math.Round(time, 4)
                    },
                    Source = "fallback"
                };
            })
            .OrderByDescending(x => x.Score)
            .Take(3)
            .ToList();

        for (var i = 0; i < ranked.Count; i++) ranked[i].Rank = i + 1;
        return ranked;
    }
}

public class RouteService(HttpClient http, FoodRescueContext db, ILogger<RouteService> logger) : IRouteService
{
    public async Task<RouteDto> GetBestRouteAsync(int deliveryId)
    {
        var c = await db.Deliveries.AsNoTracking()
            .Where(d => d.Id == deliveryId)
            .Select(d => new
            {
                RLat = d.DonationRequest.Donation.Restaurant.Latitude,
                RLng = d.DonationRequest.Donation.Restaurant.Longitude,
                CLat = d.DonationRequest.Charity.Latitude,
                CLng = d.DonationRequest.Charity.Longitude
            })
            .FirstOrDefaultAsync();

        if (c is null || c.RLat is null || c.RLng is null || c.CLat is null || c.CLng is null)
            throw new InvalidOperationException("Restaurant or charity has no coordinates");

        var startLat = (double)c.RLat.Value;
        var startLng = (double)c.RLng.Value;
        var goalLat = (double)c.CLat.Value;
        var goalLng = (double)c.CLng.Value;

        var req = new
        {
            start = new { lat = startLat, lng = startLng },
            goal = new { lat = goalLat, lng = goalLng }
        };

    try
{
    var res = await http.PostAsJsonAsync("/route", req);

    res.EnsureSuccessStatusCode();

    var result = await res.Content.ReadFromJsonAsync<RouteDto>();

    if (result != null)
        return result;

    throw new JsonException("Route service returned an empty response.");
}
catch (Exception ex) when (
    ex is HttpRequestException or
    TaskCanceledException or
    JsonException
)
{
    logger.LogWarning(
        ex,
        "Route service failed. Returning a straight-line fallback."
    );

    return new RouteDto
    {
        Algorithm = "straight-line (fallback)",
        DistanceKm = Math.Round(
            GeoMath.DistanceKm(
                startLat,
                startLng,
                goalLat,
                goalLng
            ),
            2
        ),
        NodesExplored = 2,
        Path =
        [
            new GeoPointDto
            {
                Lat = startLat,
                Lng = startLng
            },
            new GeoPointDto
            {
                Lat = goalLat,
                Lng = goalLng
            }
        ]
    };
}
            
        }
    }


internal static class GeoMath
{
    public static double DistanceKm(double lat1, double lng1, double lat2, double lng2)
    {
        const double earthRadiusKm = 6371.0;
        var dLat = ToRad(lat2 - lat1);
        var dLng = ToRad(lng2 - lng1);
        var a = Math.Sin(dLat / 2) * Math.Sin(dLat / 2)
                + Math.Cos(ToRad(lat1)) * Math.Cos(ToRad(lat2)) * Math.Sin(dLng / 2) * Math.Sin(dLng / 2);
        return earthRadiusKm * 2 * Math.Atan2(Math.Sqrt(a), Math.Sqrt(1 - a));
    }

    private static double ToRad(double degrees) => degrees * Math.PI / 180.0;
}
