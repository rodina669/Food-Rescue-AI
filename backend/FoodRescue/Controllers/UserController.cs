using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using FoodRescue.Data;
using FoodRescue.DTOs;
using FoodRescue.Extensions;
using FoodRescue.Models;
using FoodRescue.Services;

namespace FoodRescue.Controllers;

[ApiController]
[Route("api/users")]
[Authorize]
public class UsersController(
    FoodRescueContext db,
    IPasswordHasher<AppUser> hasher,
    ITokenService tokenService) : ControllerBase
{
    // ---------- Current user ----------

    [HttpGet("profile")]
    public async Task<ActionResult<UserResponse>> GetProfile()
    {
        var user = await FindAsync(User.GetUserId());
        if (user is null) return Unauthorized();

        return UserResponse.From(user);
    }

    [HttpPut("profile")]
    public async Task<ActionResult<UserResponse>> UpdateProfile(UpdateProfileRequest request)
    {
        var user = await FindAsync(User.GetUserId());
        if (user is null) return Unauthorized();

        user.Name = request.Name.Trim();
        user.Phone = request.Phone;

        if (user.Restaurant is { } restaurant)
        {
            if (request.SourceType is not null)
            {
                var sourceType = Match(SourceTypes.All, request.SourceType);
                if (sourceType is null)
                    return Invalid(nameof(request.SourceType), SourceTypes.All);
                restaurant.SourceType = sourceType;
            }

            restaurant.Name = request.BusinessName?.Trim() ?? restaurant.Name;
            restaurant.City = request.City;
            restaurant.Address = request.Address;
            restaurant.Latitude = request.Latitude ?? restaurant.Latitude;
            restaurant.Longitude = request.Longitude ?? restaurant.Longitude;
        }

        if (user.Charity is { } charity)
        {
            charity.Name = request.BusinessName?.Trim() ?? charity.Name;
            charity.City = request.City;
            charity.Address = request.Address;
            charity.Latitude = request.Latitude ?? charity.Latitude;
            charity.Longitude = request.Longitude ?? charity.Longitude;
            charity.Capacity = request.Capacity ?? charity.Capacity;
            charity.CurrentDemand = request.CurrentDemand ?? charity.CurrentDemand;
        }

        if (user.Volunteer is { } volunteer)
        {
            if (request.VehicleType is not null)
            {
                var vehicleType = Match(VehicleTypes.All, request.VehicleType);
                if (vehicleType is null)
                    return Invalid(nameof(request.VehicleType), VehicleTypes.All);
                volunteer.VehicleType = vehicleType;
            }

            volunteer.City = request.City;
            volunteer.IsAvailable = request.IsAvailable ?? volunteer.IsAvailable;
        }

        await db.SaveChangesAsync();
        return UserResponse.From(user);
    }

    // Old tokens stop working after this, so a new one is returned
    [HttpPut("change-password")]
    public async Task<ActionResult<AuthResponse>> ChangePassword(ChangePasswordRequest request)
    {
        var user = await FindAsync(User.GetUserId());
        if (user is null) return Unauthorized();

        var result = hasher.VerifyHashedPassword(user, user.PasswordHash, request.CurrentPassword);
        if (result == PasswordVerificationResult.Failed)
        {
            ModelState.AddModelError(nameof(request.CurrentPassword), "Current password is wrong.");
            return ValidationProblem(ModelState);
        }

        user.PasswordHash = hasher.HashPassword(user, request.NewPassword);
        await db.SaveChangesAsync();

        var (token, expiresAt) = tokenService.CreateToken(user);
        return new AuthResponse(token, expiresAt, UserResponse.From(user));
    }

    [HttpPut("location")]
    [Authorize(Roles = Roles.Restaurant + "," + Roles.Charity)]
    public async Task<ActionResult<UserResponse>> UpdateLocation(UpdateLocationRequest request)
    {
        var user = await FindAsync(User.GetUserId());
        if (user is null) return Unauthorized();

        if (user.Restaurant is { } restaurant)
        {
            restaurant.Latitude = request.Latitude;
            restaurant.Longitude = request.Longitude;
        }
        else if (user.Charity is { } charity)
        {
            charity.Latitude = request.Latitude;
            charity.Longitude = request.Longitude;
        }
        else
        {
            return NotFound();
        }

        await db.SaveChangesAsync();
        return UserResponse.From(user);
    }

    // ---------- Admin only ----------

    [HttpGet]
    [Authorize(Roles = Roles.Admin)]
    public async Task<ActionResult<PagedResponse<UserResponse>>> GetUsers(
        [FromQuery] string? role, [FromQuery] int page = 1, [FromQuery] int pageSize = 20)
    {
        page = Math.Clamp(page, 1, 100000);
        pageSize = Math.Clamp(pageSize, 1, 100);

        var query = db.Users.AsNoTracking();
        if (!string.IsNullOrWhiteSpace(role))
            query = query.Where(u => u.Role == role);

        var total = await query.CountAsync();
        var users = await query
            .WithProfile()
            .OrderBy(u => u.Id)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        var items = users.Select(UserResponse.From).ToList();
        return new PagedResponse<UserResponse>(items, page, pageSize, total);
    }

    [HttpGet("{id:int}")]
    [Authorize(Roles = Roles.Admin)]
    public async Task<ActionResult<UserResponse>> GetUser(int id)
    {
        var user = await FindAsync(id);
        if (user is null) return NotFound();

        return UserResponse.From(user);
    }

    // ---------- Helpers ----------

    private Task<AppUser?> FindAsync(int id) =>
        db.Users.WithProfile().SingleOrDefaultAsync(u => u.Id == id);

    private static string? Match(string[] allowed, string value) =>
        allowed.FirstOrDefault(a => a.Equals(value, StringComparison.OrdinalIgnoreCase));

    private ActionResult Invalid(string field, string[] allowed)
    {
        ModelState.AddModelError(field, $"{field} must be one of: {string.Join(", ", allowed)}");
        return ValidationProblem(ModelState);
    }
}
