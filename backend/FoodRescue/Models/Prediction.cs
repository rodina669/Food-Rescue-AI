using System;
using System.Collections.Generic;

namespace FoodRescue.Models;

public partial class Prediction
{
    public int Id { get; set; }

    public int RestaurantId { get; set; }

    public DateOnly PredictionDate { get; set; }

    public int PredictedSurplus { get; set; }

    public decimal? Confidence { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual Restaurant Restaurant { get; set; } = null!;
}