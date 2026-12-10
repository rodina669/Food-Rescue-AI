using FoodRescue.DTOs;

namespace FoodRescue.Services;

public class MockPredictionService : IPredictionService
{
    public Task<PredictionDto> PredictSurplusAsync(PredictSurplusRequest req) =>
        Task.FromResult(new PredictionDto { PredictedSurplus = 25, SurplusRate = 0.2 });
}

public class MockRecommendationService : IRecommendationService
{
    public Task<List<CharityScoreDto>> GetRankedCharitiesAsync(int donationId) =>
        Task.FromResult(new List<CharityScoreDto>
        {
            new() { CharityId = 1, CharityName = "Charity A", Score = 0.87, DistanceKm = 2.0, TravelMinEstimated = 4, Rank = 1 },
            new() { CharityId = 3, CharityName = "Charity C", Score = 0.81, DistanceKm = 3.0, TravelMinEstimated = 6, Rank = 2 },
            new() { CharityId = 2, CharityName = "Charity B", Score = 0.65, DistanceKm = 5.0, TravelMinEstimated = 10, Rank = 3 }
        });
}

public class MockRouteService : IRouteService
{
    public Task<RouteDto> GetBestRouteAsync(int deliveryId) =>
        Task.FromResult(new RouteDto
        {
            Algorithm = "astar",
            DistanceKm = 2.5,
            NodesExplored = 4,
            Path = [new() { Lat = 30.7865, Lng = 31.0004 }, new() { Lat = 30.7885, Lng = 30.9790 }]
        });
}