namespace FoodRescue.Constants;

public static class DonationStatus
{
    public const string Available = "Available";
    public const string Requested = "Requested";
    public const string Accepted = "Accepted";
    public const string PickedUp = "Picked Up";
    public const string Delivered = "Delivered";
    public const string Cancelled = "Cancelled";
    public const string Expired = "Expired";
}

public static class RequestStatus
{
    public const string Pending = "Pending";
    public const string Accepted = "Accepted";
    public const string Rejected = "Rejected";
    public const string Cancelled = "Cancelled";
}

public static class DeliveryStatus
{
    public const string Assigned = "Assigned";
    public const string PickedUp = "Picked Up";
    public const string Delivered = "Delivered";
    public const string Cancelled = "Cancelled";
}

public static class FoodCategories
{
    public static readonly string[] All =
    {
        "Cooked Meals", "Bakery", "Dairy", "Fruits & Vegetables",
        "Desserts", "Beverages", "Meat & Poultry"
    };
}