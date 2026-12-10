using FoodRescue.Data;
using FoodRescue.DTOs;
using FoodRescue.Models;
using FoodRescue.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace FoodRescue.Controllers;

[ApiController]
[Route("api/predictions")]
[Authorize]
public class PredictionsController(
    IPredictionService prediction,
    FoodRescueContext db) : ControllerBase
{
    private ObjectResult Forbidden() =>
        StatusCode(StatusCodes.Status403Forbidden, new { message = "You are not allowed to access this resource" });

    // POST /api/predictions  (المطعم بس، ولمطعمه هو بس)
    [HttpPost]
    [Authorize(Roles = Roles.Restaurant)]
    public async Task<IActionResult> Predict(PredictSurplusRequest req)
    {
        var myRestaurantId = await db.RestaurantIdAsync(User.GetUserId());
        if (myRestaurantId is null)
            return BadRequest(new { message = "No restaurant profile is linked to this account" });
        if (req.RestaurantId != myRestaurantId)
            return Forbidden();

        try
        {
            var result = await prediction.PredictSurplusAsync(req);

            var entity = new Prediction
            {
                RestaurantId = myRestaurantId.Value,
                PredictionDate = DateOnly.FromDateTime(DateTime.Now),
                PredictedSurplus = (int)Math.Round((double)result.PredictedSurplus),
                Confidence = null,
                CreatedAt = DateTime.Now
            };

            db.Predictions.Add(entity);
            await db.SaveChangesAsync();

            return Ok(result);
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException or System.Text.Json.JsonException)
        {
            return StatusCode(503, new { message = "Prediction service is unavailable" });
        }
    }

    // GET /api/predictions/restaurant/{restaurantId}  (صاحب المطعم أو الأدمن)
    [HttpGet("restaurant/{restaurantId:int}")]
    [Authorize(Roles = Roles.Restaurant + "," + Roles.Admin)]
    public async Task<IActionResult> GetByRestaurant(int restaurantId)
    {
        if (!User.IsInRole(Roles.Admin) && await db.RestaurantIdAsync(User.GetUserId()) != restaurantId)
            return Forbidden();

        var list = await db.Predictions
            .AsNoTracking()
            .Where(p => p.RestaurantId == restaurantId)
            .OrderByDescending(p => p.CreatedAt)
            .Select(p => new
            {
                p.Id,
                p.RestaurantId,
                p.PredictionDate,
                p.PredictedSurplus,
                p.Confidence,
                p.CreatedAt
            })
            .ToListAsync();

        return Ok(list);
    }
}