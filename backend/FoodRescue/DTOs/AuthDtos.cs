using System.ComponentModel.DataAnnotations;

namespace FoodRescue.DTOs;

public class RegisterRequest
{
    [Required, StringLength(100, MinimumLength = 3)]
    public string Name { get; set; } = string.Empty;

    [Required, EmailAddress, StringLength(150)]
    [RegularExpression(@"^[\x21-\x7E]+$", ErrorMessage = "Email must use English characters.")]
    public string Email { get; set; } = string.Empty;

    [Required, RegularExpression(Patterns.Password, ErrorMessage = Patterns.PasswordError)]
    public string Password { get; set; } = string.Empty;

    [Required, RegularExpression(Patterns.Phone, ErrorMessage = Patterns.PhoneError)]
    public string Phone { get; set; } = string.Empty;

    /// <summary>Restaurant, Charity or Volunteer</summary>
    [Required]
    public string Role { get; set; } = string.Empty;

    [StringLength(50)]
    public string? City { get; set; }

    // Restaurant & Charity
    [StringLength(255)]
    public string? Address { get; set; }

    [Range(-90, 90)]
    public decimal? Latitude { get; set; }

    [Range(-180, 180)]
    public decimal? Longitude { get; set; }

    // Restaurant only: Restaurant, Bakery or Supermarket
    public string? SourceType { get; set; }

    // Charity only
    [Range(0, 100000)]
    public int? Capacity { get; set; }

    [Range(0, 100000)]
    public int? CurrentDemand { get; set; }

    // Volunteer only: Car, Motorcycle, Bicycle or Van
    public string? VehicleType { get; set; }
}

public class LoginRequest
{
    [Required, EmailAddress]
    public string Email { get; set; } = string.Empty;

    [Required, StringLength(100)]
    public string Password { get; set; } = string.Empty;
}

public record AuthResponse(string Token, DateTime ExpiresAt, UserResponse User);
