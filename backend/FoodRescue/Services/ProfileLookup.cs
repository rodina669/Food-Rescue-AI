using FoodRescue.Data;
using Microsoft.EntityFrameworkCore;

namespace FoodRescue.Services;

// بيحوّل الـ UserId اللي في الـ Token لـ RestaurantId أو CharityId أو VolunteerId
public static class ProfileLookup
{
    public static Task<int?> RestaurantIdAsync(this FoodRescueContext db, int userId) =>
        db.Restaurants.AsNoTracking()
            .Where(r => r.UserId == userId)
            .Select(r => (int?)r.Id)
            .FirstOrDefaultAsync();

    public static Task<int?> CharityIdAsync(this FoodRescueContext db, int userId) =>
        db.Charities.AsNoTracking()
            .Where(c => c.UserId == userId)
            .Select(c => (int?)c.Id)
            .FirstOrDefaultAsync();

    public static Task<int?> VolunteerIdAsync(this FoodRescueContext db, int userId) =>
        db.Volunteers.AsNoTracking()
            .Where(v => v.UserId == userId)
            .Select(v => (int?)v.Id)
            .FirstOrDefaultAsync();
}
