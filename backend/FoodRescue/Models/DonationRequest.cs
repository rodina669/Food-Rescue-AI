using System;
using System.Collections.Generic;

namespace FoodRescue.Models;

public partial class DonationRequest
{
    public int Id { get; set; }

    public int DonationId { get; set; }

    public int CharityId { get; set; }

    public string Status { get; set; } = null!;

    public DateTime RequestedAt { get; set; }

    public virtual Charity Charity { get; set; } = null!;

    public virtual Delivery? Delivery { get; set; }

    public virtual Donation Donation { get; set; } = null!;
}
