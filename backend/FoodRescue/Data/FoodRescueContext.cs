using System;
using System.Collections.Generic;
using FoodRescue.Models;
using Microsoft.EntityFrameworkCore;

namespace FoodRescue.Data;

public partial class FoodRescueContext : DbContext
{
  

    public FoodRescueContext(DbContextOptions<FoodRescueContext> options)
        : base(options)
    {
    }

    public virtual DbSet<Charity> Charities { get; set; }

    public virtual DbSet<Delivery> Deliveries { get; set; }

    public virtual DbSet<Donation> Donations { get; set; }

    public virtual DbSet<DonationRequest> DonationRequests { get; set; }

    public virtual DbSet<Notification> Notifications { get; set; }

    public virtual DbSet<Prediction> Predictions { get; set; }

    public virtual DbSet<Restaurant> Restaurants { get; set; }

    public virtual DbSet<AppUser> Users { get; set; }

    public virtual DbSet<Volunteer> Volunteers { get; set; }

    

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Charity>(entity =>
        {
            entity.HasIndex(e => e.UserId, "UQ_Charities_UserId").IsUnique();

            entity.Property(e => e.Address).HasMaxLength(255);
            entity.Property(e => e.City).HasMaxLength(50);
            entity.Property(e => e.Latitude).HasColumnType("decimal(9, 6)");
            entity.Property(e => e.Longitude).HasColumnType("decimal(9, 6)");
            entity.Property(e => e.Name).HasMaxLength(150);

            entity.HasOne(d => d.User).WithOne(p => p.Charity)
                .HasForeignKey<Charity>(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Charities_Users");
        });

        modelBuilder.Entity<Delivery>(entity =>
        {
            entity.HasIndex(e => e.VolunteerId, "IX_Deliveries_VolunteerId");

            entity.HasIndex(e => e.DonationRequestId, "UQ_Deliveries_DonationRequestId").IsUnique();

            entity.Property(e => e.DeliveryTime).HasColumnType("datetime");
            entity.Property(e => e.PickupTime).HasColumnType("datetime");
            entity.Property(e => e.Status)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("Assigned", "DF_Deliveries_Status");

            entity.HasOne(d => d.DonationRequest).WithOne(p => p.Delivery)
                .HasForeignKey<Delivery>(d => d.DonationRequestId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Deliveries_DonationRequests");

            entity.HasOne(d => d.Volunteer).WithMany(p => p.Deliveries)
                .HasForeignKey(d => d.VolunteerId)
                .HasConstraintName("FK_Deliveries_Volunteers");
        });

        modelBuilder.Entity<Donation>(entity =>
        {
            entity.HasIndex(e => e.RestaurantId, "IX_Donations_RestaurantId");

            entity.HasIndex(e => new { e.Status, e.ExpiryTime }, "IX_Donations_Status");

            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(getdate())", "DF_Donations_CreatedAt")
                .HasColumnType("datetime");
            entity.Property(e => e.ExpiryTime).HasColumnType("datetime");
            entity.Property(e => e.FoodCategory)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.Status)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("Available", "DF_Donations_Status");

            entity.HasOne(d => d.Restaurant).WithMany(p => p.Donations)
                .HasForeignKey(d => d.RestaurantId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Donations_Restaurants");
        });

        modelBuilder.Entity<DonationRequest>(entity =>
        {
            entity.HasIndex(e => e.CharityId, "IX_DonationRequests_CharityId");

            entity.HasIndex(e => e.DonationId, "IX_DonationRequests_DonationId");

            entity.HasIndex(e => new { e.DonationId, e.CharityId }, "UX_DonationRequests_Donation_Charity").IsUnique();

            entity.HasIndex(e => e.DonationId, "UX_DonationRequests_OneAccepted")
                .IsUnique()
                .HasFilter("([Status]='Accepted')");

            entity.Property(e => e.RequestedAt)
                .HasDefaultValueSql("(getdate())", "DF_DonationRequests_RequestedAt")
                .HasColumnType("datetime");
            entity.Property(e => e.Status)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("Pending", "DF_DonationRequests_Status");

            entity.HasOne(d => d.Charity).WithMany(p => p.DonationRequests)
                .HasForeignKey(d => d.CharityId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_DonationRequests_Charities");

            entity.HasOne(d => d.Donation).WithMany(p => p.DonationRequests)
    .HasForeignKey(d => d.DonationId)
    .OnDelete(DeleteBehavior.ClientSetNull)
    .HasConstraintName("FK_DonationRequests_Donations");
        });

        modelBuilder.Entity<Notification>(entity =>
        {
            entity.HasIndex(e => new { e.UserId, e.IsRead }, "IX_Notifications_UserId");

            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(getdate())", "DF_Notifications_CreatedAt")
                .HasColumnType("datetime");
            entity.Property(e => e.Message).HasMaxLength(500);

            entity.HasOne(d => d.User).WithMany(p => p.Notifications)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Notifications_Users");
        });

        modelBuilder.Entity<Prediction>(entity =>
        {
            entity.HasIndex(e => new { e.RestaurantId, e.PredictionDate }, "IX_Predictions_RestaurantId");

            entity.Property(e => e.Confidence).HasColumnType("decimal(5, 2)");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(getdate())", "DF_Predictions_CreatedAt")
                .HasColumnType("datetime");

            entity.HasOne(d => d.Restaurant).WithMany(p => p.Predictions)
                .HasForeignKey(d => d.RestaurantId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Predictions_Restaurants");
        });

        modelBuilder.Entity<Restaurant>(entity =>
        {
            entity.HasIndex(e => e.City, "IX_Restaurants_City");

            entity.HasIndex(e => e.CenterId, "UX_Restaurants_CenterId")
                .IsUnique()
                .HasFilter("([CenterId] IS NOT NULL)");

            entity.HasIndex(e => e.UserId, "UX_Restaurants_UserId")
                .IsUnique()
                .HasFilter("([UserId] IS NOT NULL)");

            entity.Property(e => e.Address).HasMaxLength(255);
            entity.Property(e => e.City).HasMaxLength(50);
            entity.Property(e => e.Latitude).HasColumnType("decimal(9, 6)");
            entity.Property(e => e.Longitude).HasColumnType("decimal(9, 6)");
            entity.Property(e => e.Name).HasMaxLength(150);
            entity.Property(e => e.SourceType)
                .HasMaxLength(20)
                .IsUnicode(false);

            entity.HasOne(d => d.User).WithOne(p => p.Restaurant)
                .HasForeignKey<Restaurant>(d => d.UserId)
                .HasConstraintName("FK_Restaurants_Users");
        });

        modelBuilder.Entity<AppUser>(entity =>
        {
            entity.HasIndex(e => e.Email, "UQ_Users_Email").IsUnique();

            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(getdate())", "DF_Users_CreatedAt")
                .HasColumnType("datetime");
            entity.Property(e => e.Email)
                .HasMaxLength(150)
                .IsUnicode(false);
            entity.Property(e => e.Name).HasMaxLength(100);
            entity.Property(e => e.PasswordHash)
                .HasMaxLength(255)
                .IsUnicode(false);
            entity.Property(e => e.Phone)
                .HasMaxLength(20)
                .IsUnicode(false);
            entity.Property(e => e.Role)
                .HasMaxLength(20)
                .IsUnicode(false);
        });

        modelBuilder.Entity<Volunteer>(entity =>
        {
            entity.HasIndex(e => e.UserId, "UQ_Volunteers_UserId").IsUnique();

            entity.Property(e => e.City).HasMaxLength(50);
            entity.Property(e => e.IsAvailable).HasDefaultValue(true, "DF_Volunteers_IsAvailable");
            entity.Property(e => e.VehicleType)
                .HasMaxLength(30)
                .IsUnicode(false);

            entity.HasOne(d => d.User).WithOne(p => p.Volunteer)
                .HasForeignKey<Volunteer>(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Volunteers_Users");
        });

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
