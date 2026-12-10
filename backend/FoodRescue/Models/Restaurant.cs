using System;
using System.Collections.Generic;

namespace FoodRescue.Models;

public partial class Restaurant
{
    public int Id { get; set; }

    public int? UserId { get; set; }

    public int? CenterId { get; set; }

    public string Name { get; set; } = null!;

    public string SourceType { get; set; } = null!;

    public string? City { get; set; }

    public string? Address { get; set; }

    public decimal? Latitude { get; set; }

    public decimal? Longitude { get; set; }

    public virtual ICollection<Donation> Donations { get; set; } = new List<Donation>();

    public virtual ICollection<Prediction> Predictions { get; set; } = new List<Prediction>();

    public virtual AppUser? User { get; set; }
}
