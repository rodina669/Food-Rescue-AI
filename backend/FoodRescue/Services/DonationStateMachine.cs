using FoodRescue.Constants;

namespace FoodRescue.Services;

public static class DonationStateMachine
{
    private static readonly Dictionary<string, string[]> Allowed = new()
    {
        [DonationStatus.Available] = [DonationStatus.Requested, DonationStatus.Accepted, DonationStatus.Cancelled, DonationStatus.Expired],
        [DonationStatus.Requested] = [DonationStatus.Available, DonationStatus.Accepted, DonationStatus.Cancelled, DonationStatus.Expired],
        [DonationStatus.Accepted] = [DonationStatus.PickedUp, DonationStatus.Cancelled, DonationStatus.Expired],
        [DonationStatus.PickedUp] = [DonationStatus.Delivered],
        [DonationStatus.Delivered] = [],
        [DonationStatus.Cancelled] = [],
        [DonationStatus.Expired] = []
    };

    public static bool CanTransition(string from, string to) =>
        Allowed.TryGetValue(from, out var next) && next.Contains(to);
}
