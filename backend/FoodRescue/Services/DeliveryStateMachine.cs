using FoodRescue.Constants;

namespace FoodRescue.Services;

public static class DeliveryStateMachine
{
    private static readonly Dictionary<string, string[]> Allowed = new()
    {
        [DeliveryStatus.Assigned] = [DeliveryStatus.PickedUp, DeliveryStatus.Cancelled],
        [DeliveryStatus.PickedUp] = [DeliveryStatus.Delivered],
        [DeliveryStatus.Delivered] = [],
        [DeliveryStatus.Cancelled] = []
    };

    public static bool CanTransition(string from, string to) =>
        Allowed.TryGetValue(from, out var next) && next.Contains(to);
}