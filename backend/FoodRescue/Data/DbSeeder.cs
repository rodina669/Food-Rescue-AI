using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using FoodRescue.Models;

namespace FoodRescue.Data;

public static class DbSeeder
{
    public const string Placeholder = "CHANGE_ME_PLACEHOLDER";

    // Development only: gives the seeded demo users a real password hash
    public static async Task HashDemoPasswordsAsync(IServiceProvider services, IConfiguration config)
    {
        var password = config["DemoPassword"];
        if (string.IsNullOrWhiteSpace(password)) return;

        using var scope = services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<FoodRescueContext>();
        var hasher = scope.ServiceProvider.GetRequiredService<IPasswordHasher<AppUser>>();

        var users = await db.Users.Where(u => u.PasswordHash == Placeholder).ToListAsync();
        if (users.Count == 0) return;

        foreach (var user in users)
            user.PasswordHash = hasher.HashPassword(user, password);

        await db.SaveChangesAsync();
    }
}
