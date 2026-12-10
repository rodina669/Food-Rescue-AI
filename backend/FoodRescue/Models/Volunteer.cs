using System;
using System.Collections.Generic;

namespace FoodRescue.Models;

public partial class Volunteer
{
    public int Id { get; set; }

    public int UserId { get; set; }

    public string? City { get; set; }

    public string? VehicleType { get; set; }

    public bool IsAvailable { get; set; }

    public virtual ICollection<Delivery> Deliveries { get; set; } = new List<Delivery>();

    public virtual AppUser User { get; set; } = null!;
}
