using System.ComponentModel.DataAnnotations;
using FoodRescue.Models;

namespace FoodRescue.DTOs;

/// <summary>Id = RestaurantId, CharityId or VolunteerId depending on the role</summary>
public record ProfileResponse(
    int Id,
    string? BusinessName = null,
    string? City = null,
    string? Address = null,
    decimal? Latitude = null,
    decimal? Longitude = null,
    string? SourceType = null,
    int? Capacity = null,
    int? CurrentDemand = null,
    string? VehicleType = null,
    bool? IsAvailable = null);

public record UserResponse(
    int Id,
    string Name,
    string Email,
    string? Phone,
    string Role,
    DateTime CreatedAt,
    ProfileResponse? Profile)
{
    public static UserResponse From(AppUser u) =>
        new(u.Id, u.Name, u.Email, u.Phone, u.Role, u.CreatedAt, ToProfile(u));

    private static ProfileResponse? ToProfile(AppUser u)
    {
        if (u.Restaurant is { } r)
            return new(r.Id, r.Name, r.City, r.Address, r.Latitude, r.Longitude,
                SourceType: r.SourceType);

        if (u.Charity is { } c)
            return new(c.Id, c.Name, c.City, c.Address, c.Latitude, c.Longitude,
                Capacity: c.Capacity, CurrentDemand: c.CurrentDemand);

        if (u.Volunteer is { } v)
            return new(v.Id, City: v.City,
                VehicleType: v.VehicleType, IsAvailable: v.IsAvailable);

        return null;
    }
}

// Name, Phone, City, Address and location are replaced.
// BusinessName and the role-specific fields keep their old value if omitted.
public class UpdateProfileRequest
{
    [Required, StringLength(100, MinimumLength = 3)]
    public string Name { get; set; } = string.Empty;

    [Required, RegularExpression(Patterns.Phone, ErrorMessage = Patterns.PhoneError)]
    public string Phone { get; set; } = string.Empty;

    [StringLength(150, MinimumLength = 3)]
    public string? BusinessName { get; set; }

    [StringLength(50)]
    public string? City { get; set; }

    [StringLength(255)]
    public string? Address { get; set; }

    [Range(-90, 90)]
    public decimal? Latitude { get; set; }

    [Range(-180, 180)]
    public decimal? Longitude { get; set; }

    public string? SourceType { get; set; }

    [Range(0, 100000)]
    public int? Capacity { get; set; }

    [Range(0, 100000)]
    public int? CurrentDemand { get; set; }

    public string? VehicleType { get; set; }

    public bool? IsAvailable { get; set; }
}

public class ChangePasswordRequest
{
    [Required, StringLength(100)]
    public string CurrentPassword { get; set; } = string.Empty;

    [Required, RegularExpression(Patterns.Password, ErrorMessage = Patterns.PasswordError)]
    public string NewPassword { get; set; } = string.Empty;
}

public record PagedResponse<T>(IReadOnlyList<T> Items, int Page, int PageSize, int TotalCount);
public class UpdateLocationRequest
{
    [Required, Range(-90, 90)]
    public decimal? Latitude { get; set; }

    [Required, Range(-180, 180)]
    public decimal? Longitude { get; set; }
}
