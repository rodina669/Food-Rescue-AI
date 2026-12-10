using System.ComponentModel.DataAnnotations;
using System.Security.Cryptography;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using FoodRescue.Data;
using FoodRescue.DTOs;
using FoodRescue.Models;
using FoodRescue.Services;

namespace FoodRescue.Controllers;

[ApiController]
public class PasswordController(
    FoodRescueContext db,
    IPasswordHasher<AppUser> hasher,
    IDataProtectionProvider protectionProvider) : ControllerBase
{
    private static readonly TimeSpan Lifetime = TimeSpan.FromMinutes(30);

    private readonly ITimeLimitedDataProtector _protector =
        protectionProvider.CreateProtector("PasswordReset").ToTimeLimitedDataProtector();

    // Admin only: otherwise anyone who knows an email could take over the account
    [HttpPost("api/users/{id:int}/reset-token")]
    [Authorize(Roles = Roles.Admin)]
    public async Task<ActionResult<ResetTokenResponse>> CreateResetToken(int id)
    {
        var user = await db.Users.SingleOrDefaultAsync(u => u.Id == id);
        if (user is null) return NotFound();

        // The token holds the user id + a stamp of the current password
        var payload = $"{user.Id}|{TokenService.CreateStamp(user.PasswordHash)}";
        var token = _protector.Protect(payload, Lifetime);

        return new ResetTokenResponse(token, DateTime.UtcNow.Add(Lifetime));
    }

    [HttpPost("api/auth/reset-password")]
    [AllowAnonymous]
    [EnableRateLimiting("auth")]
    public async Task<IActionResult> ResetPassword(ResetPasswordRequest request)
    {
        string payload;
        try
        {
            // Throws if the token was modified or has expired
            payload = _protector.Unprotect(request.Token);
        }
        catch (CryptographicException)
        {
            return InvalidToken();
        }

        var parts = payload.Split('|');
        var id = int.Parse(parts[0]);
        var user = await db.Users.SingleOrDefaultAsync(u => u.Id == id);

        // Stamp changes with the password, so a used token stops working
        if (user is null || TokenService.CreateStamp(user.PasswordHash) != parts[1])
            return InvalidToken();

        user.PasswordHash = hasher.HashPassword(user, request.NewPassword);
        await db.SaveChangesAsync();

        return Ok(new { message = "Password has been reset." });
    }

    private ObjectResult InvalidToken() =>
        Problem(statusCode: StatusCodes.Status400BadRequest,
            title: "Invalid or expired reset token.");
}

public record ResetTokenResponse(string Token, DateTime ExpiresAt);

public class ResetPasswordRequest
{
    [Required]
    public string Token { get; set; } = string.Empty;

    [Required, RegularExpression(Patterns.Password, ErrorMessage = Patterns.PasswordError)]
    public string NewPassword { get; set; } = string.Empty;
}
