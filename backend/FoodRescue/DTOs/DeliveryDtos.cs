using System.ComponentModel.DataAnnotations;

namespace FoodRescue.DTOs;

public class DeliveryQuery
{
    public string? Status { get; set; }
    public int? VolunteerId { get; set; }
    public int? CharityId { get; set; }
    public int? RestaurantId { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 20;
}

public class UpdateDeliveryStatusDto
{
    [Required] public string Status { get; set; } = null!;   // "Picked Up" أو "Delivered"
}

public class DeliveryDto
{
    public int Id { get; set; }
    public int DonationRequestId { get; set; }
    public int DonationId { get; set; }
    public string Status { get; set; } = null!;
    public int? VolunteerId { get; set; }
    public string? VolunteerName { get; set; }
    public DateTime? PickupTime { get; set; }
    public DateTime? DeliveryTime { get; set; }

    public string FoodCategory { get; set; } = null!;
    public int Quantity { get; set; }

    public int RestaurantId { get; set; }
    public string RestaurantName { get; set; } = null!;
    public string? RestaurantAddress { get; set; }
    public decimal? RestaurantLatitude { get; set; }
    public decimal? RestaurantLongitude { get; set; }

    public int CharityId { get; set; }
    public string CharityName { get; set; } = null!;
    public string? CharityAddress { get; set; }
    public decimal? CharityLatitude { get; set; }
    public decimal? CharityLongitude { get; set; }
}
