namespace FoodRescue.DTOs;

public class RestaurantStatsDto
{
    public int RestaurantId { get; set; }
    public int TotalDonations { get; set; }
    public int TotalMealsDonated { get; set; }
    public int ActiveDonations { get; set; }
    public int DeliveredDonations { get; set; }
    public int CancelledOrExpired { get; set; }
}