using System;
using System.Collections.Generic;

namespace FoodRescue.Models;

public partial class Donation
{
    public int Id { get; set; }

    public int RestaurantId { get; set; }

    public string FoodCategory { get; set; } = null!;

    public int Quantity { get; set; }

    public int ShelfLifeHours { get; set; }

    public DateTime ExpiryTime { get; set; }

    public string Status { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual ICollection<DonationRequest> DonationRequests { get; set; } = new List<DonationRequest>();

    public virtual Restaurant Restaurant { get; set; } = null!;
}
