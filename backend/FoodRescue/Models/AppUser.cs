using System;
using System.Collections.Generic;

namespace FoodRescue.Models;

public partial class AppUser
{
    public int Id { get; set; }

    public string Name { get; set; } = null!;

    public string Email { get; set; } = null!;

    public string PasswordHash { get; set; } = null!;

    public string? Phone { get; set; }

    public string Role { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual Charity? Charity { get; set; }

    public virtual ICollection<Notification> Notifications { get; set; } = new List<Notification>();

    public virtual Restaurant? Restaurant { get; set; }

    public virtual Volunteer? Volunteer { get; set; }
}
