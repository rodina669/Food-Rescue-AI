using Microsoft.EntityFrameworkCore;
using FoodRescue.Models;

namespace FoodRescue.Extensions;

public static class QueryExtensions
{
    public static IQueryable<AppUser> WithProfile(this IQueryable<AppUser> users) =>
        users.Include(u => u.Restaurant)
             .Include(u => u.Charity)
             .Include(u => u.Volunteer);
}
