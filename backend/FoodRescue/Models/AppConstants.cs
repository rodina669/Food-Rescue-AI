namespace FoodRescue.Models;

public static class Roles
{
    public const string Admin = "Admin";
    public const string Restaurant = "Restaurant";
    public const string Charity = "Charity";
    public const string Volunteer = "Volunteer";

    // Admin can't be created through public registration
    public static readonly string[] SelfRegister = [Restaurant, Charity, Volunteer];
}

public static class SourceTypes
{
    // Must match CK_Restaurants_SourceType
    public static readonly string[] All = ["Restaurant", "Bakery", "Supermarket"];
}

public static class VehicleTypes
{
    public static readonly string[] All = ["Car", "Motorcycle", "Bicycle", "Van"];
}

