using System;
using System.Collections.Generic;

namespace FoodRescue.Models;

public partial class Delivery
{
    public int Id { get; set; }

    public int DonationRequestId { get; set; }

    public int? VolunteerId { get; set; }

    public string Status { get; set; } = null!;

    public DateTime? PickupTime { get; set; }

    public DateTime? DeliveryTime { get; set; }

    public virtual DonationRequest DonationRequest { get; set; } = null!;

    public virtual Volunteer? Volunteer { get; set; }
}
