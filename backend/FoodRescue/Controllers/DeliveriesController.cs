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
[Route("api/deliveries")]
[Authorize]
public class DeliveriesController : ControllerBase
{
    private readonly FoodRescueContext _db;
    private readonly IRouteService _route;
    private readonly INotificationService _notify;

    public DeliveriesController(FoodRescueContext db, IRouteService route, INotificationService notify)
    {
        _db = db;
        _route = route;
        _notify = notify;
    }

    private static readonly Expression<Func<Delivery, DeliveryDto>> ToDto = d => new DeliveryDto
    {
        Id = d.Id,
        DonationRequestId = d.DonationRequestId,
        DonationId = d.DonationRequest.DonationId,
        Status = d.Status,
        VolunteerId = d.VolunteerId,
        VolunteerName = d.Volunteer == null ? null : d.Volunteer.User.Name,
        PickupTime = d.PickupTime,
        DeliveryTime = d.DeliveryTime,
        FoodCategory = d.DonationRequest.Donation.FoodCategory,
        Quantity = d.DonationRequest.Donation.Quantity,
        RestaurantId = d.DonationRequest.Donation.RestaurantId,
        RestaurantName = d.DonationRequest.Donation.Restaurant.Name,
        RestaurantAddress = d.DonationRequest.Donation.Restaurant.Address,
        RestaurantLatitude = d.DonationRequest.Donation.Restaurant.Latitude,
        RestaurantLongitude = d.DonationRequest.Donation.Restaurant.Longitude,
        CharityId = d.DonationRequest.CharityId,
        CharityName = d.DonationRequest.Charity.Name,
        CharityAddress = d.DonationRequest.Charity.Address,
        CharityLatitude = d.DonationRequest.Charity.Latitude,
        CharityLongitude = d.DonationRequest.Charity.Longitude
    };

    private ObjectResult Forbidden() =>
        StatusCode(StatusCodes.Status403Forbidden, new { message = "You are not allowed to access this resource" });

    // الأدمن، أو أطراف التوصيلة (المطعم والجمعية والمتطوع اللي استلمها)، والمتطوع يشوف المهام اللي لسه ماحدش استلمها
    private async Task<bool> CanViewAsync(DeliveryDto d)
    {
        if (User.IsInRole(Roles.Admin)) return true;
        var userId = User.GetUserId();

        if (User.IsInRole(Roles.Volunteer))
        {
            var vid = await _db.VolunteerIdAsync(userId);
            return vid is not null && (d.VolunteerId == null || d.VolunteerId == vid);
        }
        if (User.IsInRole(Roles.Restaurant)) return await _db.RestaurantIdAsync(userId) == d.RestaurantId;
        if (User.IsInRole(Roles.Charity)) return await _db.CharityIdAsync(userId) == d.CharityId;
        return false;
    }

    // GET /api/deliveries?status=Delivered&page=1&pageSize=20
    // كل واحد يشوف توصيلاته بس، والأدمن الكل
    [HttpGet]
    public async Task<ActionResult<PagedResult<DeliveryDto>>> GetAll([FromQuery] DeliveryQuery q)
    {
        var page = Math.Max(q.Page, 1);
        var pageSize = Math.Clamp(q.PageSize, 1, 100);
        var userId = User.GetUserId();

        var query = _db.Deliveries.AsNoTracking().AsQueryable();

        if (User.IsInRole(Roles.Volunteer))
        {
            var vid = await _db.VolunteerIdAsync(userId);
            if (vid is null) return Forbidden();
            var volunteerId = vid.Value;
            query = query.Where(d => d.VolunteerId == volunteerId);
        }
        else if (User.IsInRole(Roles.Restaurant))
        {
            var rid = await _db.RestaurantIdAsync(userId);
            if (rid is null) return Forbidden();
            var restaurantId = rid.Value;
            query = query.Where(d => d.DonationRequest.Donation.RestaurantId == restaurantId);
        }
        else if (User.IsInRole(Roles.Charity))
        {
            var cid = await _db.CharityIdAsync(userId);
            if (cid is null) return Forbidden();
            var charityId = cid.Value;
            query = query.Where(d => d.DonationRequest.CharityId == charityId);
        }
        else if (!User.IsInRole(Roles.Admin))
        {
            return Forbidden();
        }

        if (!string.IsNullOrWhiteSpace(q.Status)) query = query.Where(d => d.Status == q.Status);
        if (q.VolunteerId.HasValue) query = query.Where(d => d.VolunteerId == q.VolunteerId);
        if (q.CharityId.HasValue) query = query.Where(d => d.DonationRequest.CharityId == q.CharityId);
        if (q.RestaurantId.HasValue) query = query.Where(d => d.DonationRequest.Donation.RestaurantId == q.RestaurantId);

        var total = await query.CountAsync();
        var items = await query
            .OrderByDescending(d => d.Id)
            .Skip((page - 1) * pageSize).Take(pageSize)
            .Select(ToDto)
            .ToListAsync();

        return Ok(new PagedResult<DeliveryDto> { Page = page, PageSize = pageSize, TotalCount = total, Items = items });
    }

    // GET /api/deliveries/available  (المتطوع بس: المهام اللي لسه ماحدش قبلها)
    [HttpGet("available")]
    [Authorize(Roles = Roles.Volunteer)]
    public async Task<ActionResult<List<DeliveryDto>>> GetAvailable()
    {
        var items = await _db.Deliveries.AsNoTracking()
            .Where(d => d.VolunteerId == null && d.Status == DeliveryStatus.Assigned)
            .OrderBy(d => d.Id)
            .Select(ToDto)
            .ToListAsync();
        return Ok(items);
    }

    // GET /api/deliveries/5
    [HttpGet("{id:int}")]
    public async Task<ActionResult<DeliveryDto>> GetById(int id)
    {
        var dto = await _db.Deliveries.AsNoTracking().Where(d => d.Id == id).Select(ToDto).FirstOrDefaultAsync();
        if (dto is null) return NotFound(new { message = "Delivery not found" });
        if (!await CanViewAsync(dto)) return Forbidden();
        return Ok(dto);
    }

    // GET /api/deliveries/5/route  (أفضل مسار من المطعم للجمعية)
    [HttpGet("{id:int}/route")]
    public async Task<IActionResult> GetRoute(int id)
    {
        var dto = await _db.Deliveries.AsNoTracking().Where(d => d.Id == id).Select(ToDto).FirstOrDefaultAsync();
        if (dto is null) return NotFound(new { message = "Delivery not found" });
        if (!await CanViewAsync(dto)) return Forbidden();

        try
        {
            return Ok(await _route.GetBestRouteAsync(id));
        }
        catch (HttpRequestException)
        {
            return StatusCode(503, new { message = "Route service is unavailable" });
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    // PUT /api/deliveries/5/claim  (المتطوع يقبل مهمة، والـ volunteerId من الـ Token)
    [HttpPut("{id:int}/claim")]
    [Authorize(Roles = Roles.Volunteer)]
    public async Task<IActionResult> Claim(int id)
    {
        if (!await _db.Deliveries.AnyAsync(d => d.Id == id))
            return NotFound(new { message = "Delivery not found" });

        var userId = User.GetUserId();
        var volunteer = await _db.Volunteers.AsNoTracking().FirstOrDefaultAsync(v => v.UserId == userId);
        if (volunteer is null)
            return BadRequest(new { message = "No volunteer profile is linked to this account" });
        if (!volunteer.IsAvailable) return Conflict(new { message = "Volunteer is not available" });

        var volunteerId = volunteer.Id;

        // تحديث واحد مشروط: لو متطوعين اتنين ضغطوا مع بعض، واحد بس هينجح
        var affected = await _db.Deliveries
            .Where(d => d.Id == id && d.VolunteerId == null && d.Status == DeliveryStatus.Assigned)
            .ExecuteUpdateAsync(s => s.SetProperty(d => d.VolunteerId, (int?)volunteerId));

        if (affected == 0)
            return Conflict(new { message = "This delivery was already claimed or is no longer available" });

        return Ok(await _db.Deliveries.AsNoTracking().Where(d => d.Id == id).Select(ToDto).FirstAsync());
    }

    // PUT /api/deliveries/5/status  بـ {"status": "Picked Up"} أو {"status": "Delivered"}  (المتطوع اللي استلمها بس)
    [HttpPut("{id:int}/status")]
    [Authorize(Roles = Roles.Volunteer)]
    public async Task<IActionResult> UpdateStatus(int id, UpdateDeliveryStatusDto dto)
    {
        if (dto.Status != DeliveryStatus.PickedUp && dto.Status != DeliveryStatus.Delivered)
            return BadRequest(new { message = "Status must be 'Picked Up' or 'Delivered'" });

        var delivery = await _db.Deliveries
            .Include(d => d.DonationRequest).ThenInclude(r => r.Donation).ThenInclude(dn => dn.Restaurant)
            .Include(d => d.DonationRequest).ThenInclude(r => r.Charity)
            .FirstOrDefaultAsync(d => d.Id == id);
        if (delivery is null) return NotFound(new { message = "Delivery not found" });

        if (delivery.VolunteerId is null)
            return Conflict(new { message = "No volunteer has claimed this delivery yet" });

        var myVolunteerId = await _db.VolunteerIdAsync(User.GetUserId());
        if (delivery.VolunteerId != myVolunteerId) return Forbidden();

        if (!DeliveryStateMachine.CanTransition(delivery.Status, dto.Status))
            return Conflict(new { message = $"Cannot move delivery from '{delivery.Status}' to '{dto.Status}'" });

        var donation = delivery.DonationRequest.Donation;
        var donationTarget = dto.Status == DeliveryStatus.PickedUp ? DonationStatus.PickedUp : DonationStatus.Delivered;
        if (!DonationStateMachine.CanTransition(donation.Status, donationTarget))
            return Conflict(new { message = $"Donation cannot move from '{donation.Status}' to '{donationTarget}'" });

        var now = DateTime.Now;
        delivery.Status = dto.Status;
        if (dto.Status == DeliveryStatus.PickedUp) delivery.PickupTime = now;
        else delivery.DeliveryTime = now;
        donation.Status = donationTarget;   // حالة التبرع بتتحدث مع التوصيلة في نفس الـ SaveChanges

        // إشعارات
        var restaurantUserId = donation.Restaurant.UserId;
        var charityUserId = delivery.DonationRequest.Charity.UserId;

        if (dto.Status == DeliveryStatus.PickedUp)
        {
            if (restaurantUserId.HasValue)
                _notify.Add(restaurantUserId.Value, $"Your donation #{donation.Id} has been picked up by a volunteer.");
        }
        else
        {
            if (restaurantUserId.HasValue)
                _notify.Add(restaurantUserId.Value, $"Your donation #{donation.Id} has been delivered successfully.");
            _notify.Add(charityUserId, $"Donation #{donation.Id} has been delivered to your charity.");
        }

        await _db.SaveChangesAsync();
        return Ok(await _db.Deliveries.AsNoTracking().Where(d => d.Id == id).Select(ToDto).FirstAsync());
    }
}