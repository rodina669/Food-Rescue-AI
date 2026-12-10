using FoodRescue.Constants;
using FoodRescue.Data;
using Microsoft.EntityFrameworkCore;

namespace FoodRescue.Services;

public class DonationExpiryService(IServiceScopeFactory scopeFactory, ILogger<DonationExpiryService> logger)
    : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                await ExpireAsync(stoppingToken);
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                logger.LogError(ex, "Error while expiring donations");
            }

            await Task.Delay(TimeSpan.FromMinutes(1), stoppingToken);
        }
    }

    private async Task ExpireAsync(CancellationToken ct)
    {
        using var scope = scopeFactory.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<FoodRescueContext>();
        var now = DateTime.Now;

        // Picked Up مش داخل هنا لأن الأكل مع المتطوع في الطريق
        var expired = await db.Donations
            .Where(d => (d.Status == DonationStatus.Available
                         || d.Status == DonationStatus.Requested
                         || d.Status == DonationStatus.Accepted)
                        && d.ExpiryTime < now)
            .ToListAsync(ct);

        if (expired.Count == 0) return;

        var ids = expired.Select(d => d.Id).ToList();

        var requests = await db.DonationRequests.Include(r => r.Delivery)
            .Where(r => ids.Contains(r.DonationId)
                        && (r.Status == RequestStatus.Pending || r.Status == RequestStatus.Accepted))
            .ToListAsync(ct);

        foreach (var r in requests)
        {
            r.Status = RequestStatus.Cancelled;
            if (r.Delivery is not null && r.Delivery.Status == DeliveryStatus.Assigned)
                r.Delivery.Status = DeliveryStatus.Cancelled;
        }

        foreach (var d in expired)
            d.Status = DonationStatus.Expired;

        await db.SaveChangesAsync(ct);   // كله في Transaction واحدة
        logger.LogInformation("Marked {Count} donations as Expired ({Requests} requests closed)",
            expired.Count, requests.Count);
    }
}