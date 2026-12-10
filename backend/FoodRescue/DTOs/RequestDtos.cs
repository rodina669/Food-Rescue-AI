using System.ComponentModel.DataAnnotations;

namespace FoodRescue.DTOs;

public class CreateRequestDto
{
    [Range(1, int.MaxValue)] public int DonationId { get; set; }
   
}

public class RequestQuery
{
    public int? CharityId { get; set; }
    public int? RestaurantId { get; set; }
    public int? DonationId { get; set; }
    public string? Status { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 20;
}

public class RequestDto
{
    public int Id { get; set; }
    public int DonationId { get; set; }
    public int RestaurantId { get; set; }
    public string RestaurantName { get; set; } = null!;
    public int CharityId { get; set; }
    public string CharityName { get; set; } = null!;
    public string FoodCategory { get; set; } = null!;
    public int Quantity { get; set; }
    public string DonationStatus { get; set; } = null!;
    public string Status { get; set; } = null!;
    public DateTime RequestedAt { get; set; }
    public int? DeliveryId { get; set; }
    public DateTime ExpiryTime { get; set; }
    public string? RestaurantCity { get; set; }
    public decimal? RestaurantLatitude { get; set; }
    public decimal? RestaurantLongitude { get; set; }
}
