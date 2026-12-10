using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using FoodRescue.Data;
using FoodRescue.DTOs;
using FoodRescue.Extensions;
using FoodRescue.Models;
using FoodRescue.Services;

namespace FoodRescue.Controllers;

[ApiController]
[Route("api/auth")]
[AllowAnonymous]
[EnableRateLimiting("auth")]
public class AuthController(
    FoodRescueContext db,
    IPasswordHasher<AppUser> hasher,
    ITokenService tokenService) : ControllerBase
{
    [HttpPost("register")]
    public async Task<ActionResult<AuthResponse>> Register(RegisterRequest request)
    {
        var role = Match(Roles.SelfRegister, request.Role);
        if (role is null)
            return Invalid(nameof(request.Role), Roles.SelfRegister);

        var sourceType = Match(SourceTypes.All, request.SourceType ?? "Restaurant");
        if (role == Roles.Restaurant && sourceType is null)
            return Invalid(nameof(request.SourceType), SourceTypes.All);

        var vehicleType = Match(VehicleTypes.All, request.VehicleType);
        if (role == Roles.Volunteer && request.VehicleType is not null && vehicleType is null)
            return Invalid(nameof(request.VehicleType), VehicleTypes.All);

        var email = request.Email.ToLowerInvariant();
        if (await db.Users.AnyAsync(u => u.Email == email))
            return EmailTaken();

        var name = request.Name.Trim();
        var user = new AppUser
        {
            Name = name,
            Email = email,
            Phone = request.Phone,
            Role = role
        };
        user.PasswordHash = hasher.HashPassword(user, request.Password);

        switch (role)
        {
            case Roles.Restaurant:
                user.Restaurant = new Restaurant
                {
                    Name = name,
                    SourceType = sourceType!,
                    City = request.City,
                    Address = request.Address,
                    Latitude = request.Latitude,
                    Longitude = request.Longitude
                };
                break;

            case Roles.Charity:
                user.Charity = new Charity
                {
                    Name = name,
                    City = request.City,
                    Address = request.Address,
                    Latitude = request.Latitude,
                    Longitude = request.Longitude,
                    Capacity = request.Capacity ?? 0,
                    CurrentDemand = request.CurrentDemand ?? 0
                };
                break;

            case Roles.Volunteer:
                user.Volunteer = new Volunteer
                {
                    City = request.City,
                    VehicleType = vehicleType,
                    IsAvailable = true
                };
                break;
        }

        db.Users.Add(user);
        try
        {
            // One SaveChanges = one transaction (user + profile)
            await db.SaveChangesAsync();
        }
        catch (DbUpdateException ex) when (ex.InnerException is SqlException { Number: 2601 or 2627 })
        {
            return EmailTaken();
        }

        return StatusCode(StatusCodes.Status201Created, BuildResponse(user));
    }

    [HttpPost("login")]
    public async Task<ActionResult<AuthResponse>> Login(LoginRequest request)
    {
        var email = request.Email.ToLowerInvariant();
        var user = await db.Users.WithProfile().SingleOrDefaultAsync(u => u.Email == email);

        if (user is null || user.PasswordHash == DbSeeder.Placeholder)
            return InvalidCredentials();

        var result = hasher.VerifyHashedPassword(user, user.PasswordHash, request.Password);
        if (result == PasswordVerificationResult.Failed)
            return InvalidCredentials();

        if (result == PasswordVerificationResult.SuccessRehashNeeded)
        {
            user.PasswordHash = hasher.HashPassword(user, request.Password);
            await db.SaveChangesAsync();
        }

        return BuildResponse(user);
    }

    private static string? Match(string[] allowed, string? value) =>
        allowed.FirstOrDefault(a => a.Equals(value, StringComparison.OrdinalIgnoreCase));

    private ActionResult Invalid(string field, string[] allowed)
    {
        ModelState.AddModelError(field, $"{field} must be one of: {string.Join(", ", allowed)}");
        return ValidationProblem(ModelState);
    }

    private ObjectResult EmailTaken() =>
        Problem(statusCode: StatusCodes.Status409Conflict, title: "Email is already registered.");

    private ObjectResult InvalidCredentials() =>
        Problem(statusCode: StatusCodes.Status401Unauthorized, title: "Invalid email or password.");

    private AuthResponse BuildResponse(AppUser user)
    {
        var (token, expiresAt) = tokenService.CreateToken(user);
        return new AuthResponse(token, expiresAt, UserResponse.From(user));
    }
}
