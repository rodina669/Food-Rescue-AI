using FoodRescue.DTOs;

namespace FoodRescue.Services;

public interface IPredictionService
{
    Task<PredictionDto> PredictSurplusAsync(PredictSurplusRequest req);
}

public interface IRecommendationService
{
    Task<List<CharityScoreDto>> GetRankedCharitiesAsync(int donationId);
}

public interface IRouteService
{
    Task<RouteDto> GetBestRouteAsync(int deliveryId);
}
