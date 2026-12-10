using System.ComponentModel.DataAnnotations;

namespace FoodRescue.DTOs;

public class CreateDonationDto
{
    
    [Required] public string FoodCategory { get; set; } = null!;
    [Range(1, 100000)] public int Quantity { get; set; }
    [Range(1, 168)] public int ShelfLifeHours { get; set; }
    public int? TargetCharityId { get; set; }
}

public class UpdateDonationDto
{
    [Required] public string FoodCategory { get; set; } = null!;
    [Range(1, 100000)] public int Quantity { get; set; }
    [Range(1, 168)] public int ShelfLifeHours { get; set; }
}

public class DonationQuery
{
    public string? Status { get; set; }
    public string? FoodCategory { get; set; }
    public int? RestaurantId { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 20;
}

public class DonationDto
{
    public int Id { get; set; }
    public int RestaurantId { get; set; }
    public string RestaurantName { get; set; } = null!;
    public string? City { get; set; }
    public decimal? Latitude { get; set; }
    public decimal? Longitude { get; set; }
    public string FoodCategory { get; set; } = null!;
    public int Quantity { get; set; }
    public int ShelfLifeHours { get; set; }
    public DateTime ExpiryTime { get; set; }
    public string Status { get; set; } = null!;
    public DateTime CreatedAt { get; set; }
}

public class PagedResult<T>
{
    public int Page { get; set; }
    public int PageSize { get; set; }
    public int TotalCount { get; set; }
    public List<T> Items { get; set; } = new();
}

public class OfferDonationDto
{
    [Range(1, int.MaxValue)] public int CharityId { get; set; }
}
