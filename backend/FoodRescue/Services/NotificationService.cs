using FoodRescue.Data;
using FoodRescue.Models;
using Microsoft.EntityFrameworkCore;

namespace FoodRescue.Services;

public interface INotificationService
{
    // إشعار عام لأي مستخدم (DeliveriesController بيستخدمها)
    void Add(int userId, string message);

    // أحداث التبرعات
    Task DonationCreatedAsync(int donationId);
    Task DonationOfferedAsync(int donationId, int charityId);
    Task CharityAcceptedAsync(int donationId, int charityId);
    Task CharityDeclinedAsync(int donationId, int charityId);
}

public class NotificationService(FoodRescueContext db) : INotificationService
{
    private record DonationInfo(int Id, int Quantity, string FoodCategory, string RestaurantName, int? RestaurantUserId);
    private record CharityInfo(string Name, int UserId);

    // بتضيف الإشعار بس، والحفظ بيتم مع SaveChanges بتاع الـ Controller
    public void Add(int userId, string message)
    {
        db.Notifications.Add(new Notification
        {
            UserId = userId,
            Message = message,
            IsRead = false,
            CreatedAt = DateTime.Now
        });
    }

    // ===== هنا بتعدّلي نصوص الرسايل =====

    public async Task DonationCreatedAsync(int donationId)
    {
        var d = await GetDonationAsync(donationId);
        if (d?.RestaurantUserId is null) return;
        Add(d.RestaurantUserId.Value,
            $"Your donation #{d.Id} ({d.Quantity} meals of {d.FoodCategory}) was added successfully.");
    }

    public async Task DonationOfferedAsync(int donationId, int charityId)
    {
        var d = await GetDonationAsync(donationId);
        var c = await GetCharityAsync(charityId);
        if (d is null || c is null) return;
        Add(c.UserId,
            $"{d.RestaurantName} offered you donation #{d.Id} ({d.Quantity} meals of {d.FoodCategory}). Please accept or decline.");
    }

    public async Task CharityAcceptedAsync(int donationId, int charityId)
    {
        var d = await GetDonationAsync(donationId);
        var c = await GetCharityAsync(charityId);
        if (d?.RestaurantUserId is null || c is null) return;
        Add(d.RestaurantUserId.Value, $"{c.Name} accepted your donation #{d.Id}.");
    }

    public async Task CharityDeclinedAsync(int donationId, int charityId)
    {
        var d = await GetDonationAsync(donationId);
        var c = await GetCharityAsync(charityId);
        if (d?.RestaurantUserId is null || c is null) return;
        Add(d.RestaurantUserId.Value,
            $"{c.Name} declined your donation #{d.Id}. It is now open to all charities.");
    }

    // ===== دوال مساعدة =====

    private Task<DonationInfo?> GetDonationAsync(int donationId) =>
        db.Donations.AsNoTracking()
            .Where(d => d.Id == donationId)
            .Select(d => new DonationInfo(d.Id, d.Quantity, d.FoodCategory, d.Restaurant.Name, d.Restaurant.UserId))
            .FirstOrDefaultAsync();

    private Task<CharityInfo?> GetCharityAsync(int charityId) =>
        db.Charities.AsNoTracking()
            .Where(c => c.Id == charityId)
            .Select(c => new CharityInfo(c.Name, c.UserId))
            .FirstOrDefaultAsync();
}