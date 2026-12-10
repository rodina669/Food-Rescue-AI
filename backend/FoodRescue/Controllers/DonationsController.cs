using System.Linq.Expressions;
using FoodRescue.Constants;
using FoodRescue.Data;
using FoodRescue.DTOs;
using FoodRescue.Models;
using FoodRescue.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace FoodRescue.Controllers;

[ApiController]
[Route("api/donations")]
[Authorize]
public class DonationsController : ControllerBase
{
    private readonly FoodRescueContext _db;
    private readonly IRecommendationService _recommendation;
    private readonly INotificationService _notify;

    public DonationsController(FoodRescueContext db, IRecommendationService recommendation, INotificationService notify)
    {
        _db = db;
        _recommendation = recommendation;
        _notify = notify;
    }
    private static readonly Expression<Func<Donation, DonationDto>> ToDto = d => new DonationDto
    {
        Id = d.Id,
        RestaurantId = d.RestaurantId,
        RestaurantName = d.Restaurant.Name,
        City = d.Restaurant.City,
        Latitude = d.Restaurant.Latitude,
        Longitude = d.Restaurant.Longitude,
        FoodCategory = d.FoodCategory,
        Quantity = d.Quantity,
        ShelfLifeHours = d.ShelfLifeHours,
        ExpiryTime = d.ExpiryTime,
        Status = d.Status,
        CreatedAt = d.CreatedAt
    };

    private ObjectResult Forbidden() =>
        StatusCode(StatusCodes.Status403Forbidden, new { message = "You are not allowed to access this resource" });

    // صاحب المطعم أو الأدمن
    private async Task<bool> CanManageAsync(int restaurantId)
    {
        if (User.IsInRole(Roles.Admin)) return true;
        if (!User.IsInRole(Roles.Restaurant)) return false;
        return await _db.RestaurantIdAsync(User.GetUserId()) == restaurantId;
    }

    // GET /api/donations?status=Available&foodCategory=Dairy&page=1&pageSize=20
    [HttpGet]
    public async Task<ActionResult<PagedResult<DonationDto>>> GetAll([FromQuery] DonationQuery q)
    {
        var page = Math.Max(q.Page, 1);
        var pageSize = Math.Clamp(q.PageSize, 1, 100);

        var query = _db.Donations.AsNoTracking().AsQueryable();
        if (!string.IsNullOrWhiteSpace(q.Status)) query = query.Where(d => d.Status == q.Status);
        if (q.Status == DonationStatus.Available)
            query = query.Where(d => d.ExpiryTime > DateTime.Now);
        if (!string.IsNullOrWhiteSpace(q.FoodCategory)) query = query.Where(d => d.FoodCategory == q.FoodCategory);
        if (q.RestaurantId.HasValue) query = query.Where(d => d.RestaurantId == q.RestaurantId);

        var total = await query.CountAsync();
        var items = await query
            .OrderByDescending(d => d.CreatedAt)
            .Skip((page - 1) * pageSize).Take(pageSize)
            .Select(ToDto)
            .ToListAsync();

        return Ok(new PagedResult<DonationDto> { Page = page, PageSize = pageSize, TotalCount = total, Items = items });
    }

    // GET /api/donations/stats/1  (إحصائيات مطعم: صاحبه أو الأدمن بس)
    [HttpGet("stats/{restaurantId:int}")]
    public async Task<ActionResult<RestaurantStatsDto>> GetStats(int restaurantId)
    {
        if (!await _db.Restaurants.AnyAsync(r => r.Id == restaurantId))
            return NotFound(new { message = "Restaurant not found" });

        if (!await CanManageAsync(restaurantId)) return Forbidden();

        var donations = _db.Donations.AsNoTracking().Where(d => d.RestaurantId == restaurantId);

        var stats = new RestaurantStatsDto
        {
            RestaurantId = restaurantId,
            TotalDonations = await donations.CountAsync(),
            TotalMealsDonated = await donations
                .Where(d => d.Status == DonationStatus.Delivered)
                .SumAsync(d => (int?)d.Quantity) ?? 0,
            ActiveDonations = await donations.CountAsync(d =>
                d.Status == DonationStatus.Available ||
                d.Status == DonationStatus.Requested ||
                d.Status == DonationStatus.Accepted ||
                d.Status == DonationStatus.PickedUp),
            DeliveredDonations = await donations.CountAsync(d => d.Status == DonationStatus.Delivered),
            CancelledOrExpired = await donations.CountAsync(d =>
                d.Status == DonationStatus.Cancelled || d.Status == DonationStatus.Expired)
        };

        return Ok(stats);
    }

    // GET /api/donations/5/recommended-charities  (صاحب التبرع أو الأدمن)
    [HttpGet("{id:int}/recommended-charities")]
    public async Task<IActionResult> GetRecommendedCharities(int id)
    {
        var donation = await _db.Donations.AsNoTracking().FirstOrDefaultAsync(d => d.Id == id);
        if (donation is null)
            return NotFound(new { message = "Donation not found" });

        if (!await CanManageAsync(donation.RestaurantId)) return Forbidden();

        try
        {
            return Ok(await _recommendation.GetRankedCharitiesAsync(id));
        }
        catch (HttpRequestException)
        {
            return StatusCode(503, new { message = "Recommendation service is unavailable" });
        }
    }

    // GET /api/donations/5
    [HttpGet("{id:int}")]
    public async Task<ActionResult<DonationDto>> GetById(int id)
    {
        var dto = await _db.Donations.AsNoTracking().Where(d => d.Id == id).Select(ToDto).FirstOrDefaultAsync();
        return dto is null ? NotFound(new { message = "Donation not found" }) : Ok(dto);
    }

    // POST /api/donations  (المطعم بس، والـ restaurantId من الـ Token)
    [HttpPost]
    [Authorize(Roles = Roles.Restaurant)]
    public async Task<IActionResult> Create(CreateDonationDto dto)
    {
        if (!FoodCategories.All.Contains(dto.FoodCategory))
            return BadRequest(new { message = $"Invalid FoodCategory. Allowed: {string.Join(", ", FoodCategories.All)}" });

        var restaurantId = await _db.RestaurantIdAsync(User.GetUserId());
        if (restaurantId is null)
            return BadRequest(new { message = "No restaurant profile is linked to this account" });

        var targeted = dto.TargetCharityId.HasValue;
        if (targeted && !await _db.Charities.AnyAsync(c => c.Id == dto.TargetCharityId!.Value))
            return BadRequest(new { message = "Target charity not found" });

        var now = DateTime.Now;
        var donation = new Donation
        {
            RestaurantId = restaurantId.Value,
            FoodCategory = dto.FoodCategory,
            Quantity = dto.Quantity,
            ShelfLifeHours = dto.ShelfLifeHours,
            CreatedAt = now,
            ExpiryTime = now.AddHours(dto.ShelfLifeHours),
            // موجّه لجمعية = Requested (مستني ردها)، مفتوح = Available
            Status = targeted ? DonationStatus.Requested : DonationStatus.Available
        };
        _db.Donations.Add(donation);

        if (targeted)
        {
            _db.DonationRequests.Add(new DonationRequest
            {
                Donation = donation,
                CharityId = dto.TargetCharityId!.Value,
                Status = RequestStatus.Pending,
                RequestedAt = now
            });
        }

        await _db.SaveChangesAsync();   // التبرع والطلب في Transaction واحدة

        // الإشعارات بعد الحفظ، عشان التبرع يبقى موجود
        await _notify.DonationCreatedAsync(donation.Id);
        if (targeted) await _notify.DonationOfferedAsync(donation.Id, dto.TargetCharityId!.Value);
        await _db.SaveChangesAsync();

        var result = await _db.Donations.AsNoTracking().Where(d => d.Id == donation.Id).Select(ToDto).FirstAsync();
        return CreatedAtAction(nameof(GetById), new { id = donation.Id }, result);
    }
    [HttpPut("{id:int}")]
    [Authorize(Roles = Roles.Restaurant + "," + Roles.Admin)]
    public async Task<IActionResult> Update(int id, UpdateDonationDto dto)
    {
        if (!FoodCategories.All.Contains(dto.FoodCategory))
            return BadRequest(new { message = "Invalid FoodCategory" });

        var donation = await _db.Donations.FindAsync(id);
        if (donation is null) return NotFound(new { message = "Donation not found" });
        if (!await CanManageAsync(donation.RestaurantId)) return Forbidden();
        if (donation.Status != DonationStatus.Available)
            return Conflict(new { message = "Only Available donations can be edited" });

        donation.FoodCategory = dto.FoodCategory;
        donation.Quantity = dto.Quantity;
        donation.ShelfLifeHours = dto.ShelfLifeHours;
        donation.ExpiryTime = donation.CreatedAt.AddHours(dto.ShelfLifeHours);
        await _db.SaveChangesAsync();

        return Ok(await _db.Donations.AsNoTracking().Where(d => d.Id == id).Select(ToDto).FirstAsync());
    }

    // DELETE /api/donations/5  (Available أو Requested)
    [HttpDelete("{id:int}")]
    [Authorize(Roles = Roles.Restaurant + "," + Roles.Admin)]
    public async Task<IActionResult> Delete(int id)
    {
        var donation = await _db.Donations.FindAsync(id);
        if (donation is null) return NotFound(new { message = "Donation not found" });
        if (!await CanManageAsync(donation.RestaurantId)) return Forbidden();
        if (donation.Status != DonationStatus.Available && donation.Status != DonationStatus.Requested)
            return Conflict(new { message = "Only non-accepted donations can be deleted" });

        // طلبات قديمة اترفضت/اتلغت ممكن تفضل مرتبطة بالتبرع، لازم تتشال قبله
        await _db.DonationRequests.Where(r => r.DonationId == id).ExecuteDeleteAsync();
        _db.Donations.Remove(donation);
        await _db.SaveChangesAsync();
        return NoContent();
    }

    // PUT /api/donations/5/offer  بـ {"charityId": 3}
    // المطعم يشوف الجمعيات المقترحة، وبعدين يوجّه التبرع المفتوح لجمعية منهم
    [HttpPut("{id:int}/offer")]
    [Authorize(Roles = Roles.Restaurant + "," + Roles.Admin)]
    [EndpointSummary("Offer an open donation to a specific charity")]
    [EndpointDescription("Restaurant owner or Admin. Only Available, non-expired donations can be offered. Creates a Pending request for the charity and moves the donation to Requested. The charity then approves or declines it. Returns 409 if the charity already responded to this donation.")]
    public async Task<IActionResult> Offer(int id, OfferDonationDto dto)
    {
        var donation = await _db.Donations.FindAsync(id);
        if (donation is null) return NotFound(new { message = "Donation not found" });
        if (!await CanManageAsync(donation.RestaurantId)) return Forbidden();
        if (donation.Status != DonationStatus.Available)
            return Conflict(new { message = $"Only Available donations can be offered (status: {donation.Status})" });
        if (donation.ExpiryTime <= DateTime.Now)
            return Conflict(new { message = "Donation has expired" });
        if (!await _db.Charities.AnyAsync(c => c.Id == dto.CharityId))
            return NotFound(new { message = "Charity not found" });
        if (await _db.DonationRequests.AnyAsync(r => r.DonationId == id && r.CharityId == dto.CharityId))
            return Conflict(new { message = "This charity already responded to this donation" });

        _db.DonationRequests.Add(new DonationRequest
        {
            DonationId = id,
            CharityId = dto.CharityId,
            Status = RequestStatus.Pending,
            RequestedAt = DateTime.Now
        });
        donation.Status = DonationStatus.Requested;

        try
        {
            await _db.SaveChangesAsync();   // الطلب وحالة التبرع في Transaction واحدة
        }
        catch (DbUpdateException)
        {
            return Conflict(new { message = "Could not offer the donation" });
        }

        await _notify.DonationOfferedAsync(id, dto.CharityId);
        await _db.SaveChangesAsync();

        return Ok(await _db.Donations.AsNoTracking().Where(d => d.Id == id).Select(ToDto).FirstAsync());
    }

    // PUT /api/donations/5/cancel
    [HttpPut("{id:int}/cancel")]
    [Authorize(Roles = Roles.Restaurant + "," + Roles.Admin)]
    [EndpointSummary("Cancel a donation")]
    [EndpointDescription("Restaurant owner or Admin. Moves the donation to Cancelled and cancels its Pending and Accepted requests. A delivery is cancelled only if no volunteer picked it up yet (status Assigned). Once a charity has accepted the donation, the restaurant can no longer cancel it (409); only an Admin can.")]
    public async Task<IActionResult> Cancel(int id)
    {
        var donation = await _db.Donations.FindAsync(id);
        if (donation is null) return NotFound(new { message = "Donation not found" });
        if (!await CanManageAsync(donation.RestaurantId)) return Forbidden();

        // بعد ما الجمعية تقبل، المطعم مايقدرش يلغي. الأدمن بس
        if (donation.Status == DonationStatus.Accepted && !User.IsInRole(Roles.Admin))
            return Conflict(new { message = "This donation was already accepted by a charity and can no longer be cancelled by the restaurant" });

        if (!DonationStateMachine.CanTransition(donation.Status, DonationStatus.Cancelled))
            return Conflict(new { message = $"Cannot cancel a donation in status '{donation.Status}'" });

        donation.Status = DonationStatus.Cancelled;

        // الطلبات المعلقة والمقبولة تتلغي، والتوصيلة تتلغي لو لسه ماحدش استلمها
        var requests = await _db.DonationRequests.Include(r => r.Delivery)
            .Where(r => r.DonationId == id &&
                        (r.Status == RequestStatus.Pending || r.Status == RequestStatus.Accepted))
            .ToListAsync();
        foreach (var r in requests)
        {
            r.Status = RequestStatus.Cancelled;
            if (r.Delivery is not null && r.Delivery.Status == DeliveryStatus.Assigned)
                r.Delivery.Status = DeliveryStatus.Cancelled;
        }

        await _db.SaveChangesAsync();   // كله في Transaction واحدة
        return NoContent();
    }
}