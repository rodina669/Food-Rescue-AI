using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace FoodRescue.DTOs;

public class PredictionDto
{
    [JsonPropertyName("predicted_surplus")]
    public int PredictedSurplus { get; set; }

    [JsonPropertyName("surplus_rate")]
    public double SurplusRate { get; set; }
}

public class PredictSurplusRequest
{
    [Range(1, int.MaxValue)] public int RestaurantId { get; set; }

    [Range(1.0, 100000.0)] public double QuantityProduced { get; set; }

    [Required, RegularExpression("^(Restaurant|Bakery|Supermarket)$",
        ErrorMessage = "SourceType must be Restaurant, Bakery or Supermarket.")]
    public string SourceType { get; set; } = null!;

    [Required, StringLength(100)] public string Category { get; set; } = null!;

    [Range(1, 168)] public int ShelfLifeHours { get; set; }

    [Range(-50.0, 60.0)] public double Temperature { get; set; }

    [Range(1, 12)] public int? Month { get; set; }
}

// اللي الفرونت بياخده من الـ Backend
public class CharityScoreDto
{
    public int CharityId { get; set; }
    public string CharityName { get; set; } = "";
    public double Score { get; set; }
    public double DistanceKm { get; set; }
    public double TravelMinEstimated { get; set; }
    public int Rank { get; set; }
    public CharityFactorsDto? Factors { get; set; }

    // "ai" لو الرد جاي من خدمة P3، و"fallback" لو الخدمة وقعت والترتيب اتحسب محليًا
    public string Source { get; set; } = "ai";
}

public class CharityFactorsDto
{
    public double Distance { get; set; }
    public double Demand { get; set; }
    public double Capacity { get; set; }
    public double Time { get; set; }
}

// شكل الرد الجاي من Person 3 (snake_case)
public class RecommendResponse
{
    [JsonPropertyName("recommendations")]
    public List<RecommendedCharity> Recommendations { get; set; } = [];
}

public class RecommendedCharity
{
    [JsonPropertyName("charity_id")] public int CharityId { get; set; }
    [JsonPropertyName("name")] public string Name { get; set; } = "";
    [JsonPropertyName("score")] public double Score { get; set; }
    [JsonPropertyName("distance_km")] public double DistanceKm { get; set; }
    [JsonPropertyName("travel_min_estimated")] public double TravelMinEstimated { get; set; }
    [JsonPropertyName("rank")] public int Rank { get; set; }
    [JsonPropertyName("factors")] public CharityFactorsDto? Factors { get; set; }
}


public class GeoPointDto
{
    [JsonPropertyName("lat")] public double Lat { get; set; }
    [JsonPropertyName("lng")] public double Lng { get; set; }
}

public class RouteDto
{
    [JsonPropertyName("algorithm")] public string? Algorithm { get; set; }
    [JsonPropertyName("distanceKm")] public double DistanceKm { get; set; }
    [JsonPropertyName("nodesExplored")] public int NodesExplored { get; set; }
    [JsonPropertyName("path")] public List<GeoPointDto> Path { get; set; } = [];

    public double EstimatedMinutes => Math.Round(DistanceKm / 30 * 60, 1);
}