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
[Route("api/requests")]
[Authorize]
public class RequestsController : ControllerBase
{
    private readonly FoodRescueContext _db;
    private readonly INotificationService _notify;

    public RequestsController(FoodRescueContext db, INotificationService notify)
    {
        _db = db;
        _notify = notify;
    }

    private static readonly Expression<Func<DonationRequest, RequestDto>> ToDto = r => new RequestDto
    {
        Id = r.Id,
        DonationId = r.DonationId,
        RestaurantId = r.Donation.RestaurantId,
        RestaurantName = r.Donation.Restaurant.Name,
        CharityId = r.CharityId,
        CharityName = r.Charity.Name,
        FoodCategory = r.Donation.FoodCategory,
        Quantity = r.Donation.Quantity,
        ExpiryTime = r.Donation.ExpiryTime,
        RestaurantCity = r.Donation.Restaurant.City,
        RestaurantLatitude = r.Donation.Restaurant.Latitude,
        RestaurantLongitude = r.Donation.Restaurant.Longitude,
        DonationStatus = r.Donation.Status,
        Status = r.Status,
        RequestedAt = r.RequestedAt,
        DeliveryId = r.Delivery == null ? (int?)null : r.Delivery.Id
    };

    private ObjectResult Forbidden() =>
        StatusCode(StatusCodes.Status403Forbidden, new { message = "You are not allowed to access this resource" });

    // الأدمن، أو المطعم صاحب التبرع، أو الجمعية صاحبة الطلب
    private async Task<bool> CanViewAsync(int restaurantId, int charityId)
    {
        if (User.IsInRole(Roles.Admin)) return true;
        var userId = User.GetUserId();
        if (User.IsInRole(Roles.Restaurant)) return await _db.RestaurantIdAsync(userId) == restaurantId;
        if (User.IsInRole(Roles.Charity)) return await _db.CharityIdAsync(userId) == charityId;
        return false;
    }

    // GET /api/requests?status=Pending&page=1&pageSize=20
    // المطعم يشوف طلبات تبرعاته (عرض بس)، والجمعية طلباتها، والأدمن الكل
    [HttpGet]
    public async Task<ActionResult<PagedResult<RequestDto>>> GetAll([FromQuery] RequestQuery q)
    {
        var page = Math.Max(q.Page, 1);
        var pageSize = Math.Clamp(q.PageSize, 1, 100);
        var userId = User.GetUserId();

        var query = _db.DonationRequests.AsNoTracking().AsQueryable();

        if (User.IsInRole(Roles.Restaurant))
        {
            var rid = await _db.RestaurantIdAsync(userId);
            if (rid is null) return Forbidden();
            var restaurantId = rid.Value;
            query = query.Where(r => r.Donation.RestaurantId == restaurantId);
        }
        else if (User.IsInRole(Roles.Charity))
        {
            var cid = await _db.CharityIdAsync(userId);
            if (cid is null) return Forbidden();
            var charityId = cid.Value;
            query = query.Where(r => r.CharityId == charityId);
        }
        else if (!User.IsInRole(Roles.Admin))
        {
            return Forbidden();
        }

        if (q.CharityId.HasValue) query = query.Where(r => r.CharityId == q.CharityId);
        if (q.DonationId.HasValue) query = query.Where(r => r.DonationId == q.DonationId);
        if (q.RestaurantId.HasValue) query = query.Where(r => r.Donation.RestaurantId == q.RestaurantId);
        if (!string.IsNullOrWhiteSpace(q.Status)) query = query.Where(r => r.Status == q.Status);

        var total = await query.CountAsync();
        var items = await query
            .OrderByDescending(r => r.RequestedAt)
            .Skip((page - 1) * pageSize).Take(pageSize)
            .Select(ToDto)
            .ToListAsync();

        return Ok(new PagedResult<RequestDto> { Page = page, PageSize = pageSize, TotalCount = total, Items = items });
    }

    // GET /api/requests/5
    [HttpGet("{id:int}")]
    public async Task<ActionResult<RequestDto>> GetById(int id)
    {
        var dto = await _db.DonationRequests.AsNoTracking().Where(r => r.Id == id).Select(ToDto).FirstOrDefaultAsync();
        if (dto is null) return NotFound(new { message = "Request not found" });
        if (!await CanViewAsync(dto.RestaurantId, dto.CharityId)) return Forbidden();
        return Ok(dto);
    }

    // POST /api/requests  { "donationId": 104 }
    // الجمعية تقبل تبرع مفتوح (Available) مباشرة، وأول جمعية تقبل هي اللي تاخده
    [HttpPost]
    [Authorize(Roles = Roles.Charity)]
    [EndpointSummary("Charity accepts an open donation directly")]
    [EndpointDescription("Charity only. Takes an Available, non-expired donation directly. The first charity to accept wins: an Accepted request and an Assigned delivery are created and the donation moves to Accepted. Returns 409 if the donation is not open, expired, already taken by another charity, or this charity already responded to it.")]
    public async Task<IActionResult> Create(CreateRequestDto dto)
    {
        var userId = User.GetUserId();
        var charity = await _db.Charities.AsNoTracking().FirstOrDefaultAsync(c => c.UserId == userId);
        if (charity is null)
            return BadRequest(new { message = "No charity profile is linked to this account" });

        var donation = await _db.Donations.FirstOrDefaultAsync(d => d.Id == dto.DonationId);
        if (donation is null) return NotFound(new { message = "Donation not found" });

        // التبرع الموجّه لجمعية (Requested) ملوش غير الجمعية دي، وبترد عليه بـ approve أو decline
        if (donation.Status != DonationStatus.Available)
            return Conflict(new { message = $"Donation is not open (status: {donation.Status})" });

        if (donation.ExpiryTime <= DateTime.Now)
            return Conflict(new { message = "Donation has expired" });

        var alreadyRequested = await _db.DonationRequests
            .AnyAsync(r => r.DonationId == dto.DonationId && r.CharityId == charity.Id);
        if (alreadyRequested)
            return Conflict(new { message = "This charity already responded to this donation" });

        var request = new DonationRequest
        {
            DonationId = donation.Id,
            CharityId = charity.Id,
            Status = RequestStatus.Accepted,
            RequestedAt = DateTime.Now
        };
        _db.DonationRequests.Add(request);
        donation.Status = DonationStatus.Accepted;

        _db.Deliveries.Add(new Delivery
        {
            DonationRequest = request,
            Status = DeliveryStatus.Assigned
        });

        try
        {
            // Transaction واحدة. لو جمعيتين قبلوا مع بعض، الـ Index بيخلي واحدة بس تنجح
            await _db.SaveChangesAsync();
        }
        catch (DbUpdateException)
        {
            return Conflict(new { message = "This donation was already taken by another charity" });
        }

        await _notify.CharityAcceptedAsync(donation.Id, charity.Id);
        await _db.SaveChangesAsync();

        var result = await _db.DonationRequests.AsNoTracking().Where(r => r.Id == request.Id).Select(ToDto).FirstAsync();
        return Created($"/api/requests/{request.Id}", result);
    }

    // PUT /api/requests/5/approve  (الجمعية صاحبة الطلب تقبل التبرع الموجّه ليها)
    [HttpPut("{id:int}/approve")]
    [Authorize(Roles = Roles.Charity)]
    [EndpointSummary("Charity approves a donation offered to it")]
    [EndpointDescription("Charity that owns the request only. Approves a Pending request created when the restaurant offered the donation to this charity. The request becomes Accepted, the donation becomes Accepted, any other Pending requests on the same donation become Rejected, and an Assigned delivery is created for volunteers to claim. Returns 409 if the request is not Pending, the donation expired, or the donation can no longer be accepted.")]
    public async Task<IActionResult> Approve(int id)
    {
        var request = await _db.DonationRequests.Include(r => r.Donation).FirstOrDefaultAsync(r => r.Id == id);
        if (request is null) return NotFound(new { message = "Request not found" });

        if (await _db.CharityIdAsync(User.GetUserId()) != request.CharityId) return Forbidden();

        if (request.Status != RequestStatus.Pending)
            return Conflict(new { message = $"Only Pending requests can be approved (status: {request.Status})" });

        var donation = request.Donation;
        if (donation.ExpiryTime <= DateTime.Now)
            return Conflict(new { message = "Donation has expired" });

        if (!DonationStateMachine.CanTransition(donation.Status, DonationStatus.Accepted))
            return Conflict(new { message = $"Donation cannot be accepted from status '{donation.Status}'" });

        // أي طلبات معلقة تانية على نفس التبرع تتحول Rejected
        var others = await _db.DonationRequests
            .Where(r => r.DonationId == donation.Id && r.Id != id && r.Status == RequestStatus.Pending)
            .ToListAsync();
        foreach (var other in others) other.Status = RequestStatus.Rejected;

        request.Status = RequestStatus.Accepted;
        donation.Status = DonationStatus.Accepted;

        // التوصيلة بتتعمل من غير متطوع وبتستنى متطوع يقبلها
        _db.Deliveries.Add(new Delivery
        {
            DonationRequestId = request.Id,
            Status = DeliveryStatus.Assigned
        });

        try
        {
            await _db.SaveChangesAsync();
        }
        catch (DbUpdateException)
        {
            return Conflict(new { message = "This donation already has an accepted request" });
        }

        await _notify.CharityAcceptedAsync(donation.Id, request.CharityId);
        await _db.SaveChangesAsync();

        return Ok(await _db.DonationRequests.AsNoTracking().Where(r => r.Id == id).Select(ToDto).FirstAsync());
    }

    // PUT /api/requests/5/decline  (الجمعية ترفض التبرع الموجّه ليها، والتبرع يرجع متاح للكل)
    [HttpPut("{id:int}/decline")]
    [Authorize(Roles = Roles.Charity)]
    [EndpointSummary("Charity declines a donation offered to it")]
    [EndpointDescription("Charity that owns the request only. Declines a Pending request: the request becomes Rejected and, if there are no other Pending requests, the donation returns to Available for all charities. The restaurant is notified of the decline. Returns 409 if the request is not Pending.")]
    public Task<IActionResult> Decline(int id) => ClosePending(id, RequestStatus.Rejected);

    // PUT /api/requests/5/cancel  (الجمعية تلغي طلب لسه Pending)
    [HttpPut("{id:int}/cancel")]
    [Authorize(Roles = Roles.Charity)]
    [EndpointSummary("Charity cancels its own pending request")]
    [EndpointDescription("Charity that owns the request only. Cancels a request that is still Pending (the request becomes Cancelled and the donation returns to Available if there are no other Pending requests). The restaurant is not notified. An already Accepted request cannot be cancelled here (409); an Accepted donation can only be cancelled by an Admin through PUT /api/donations/{id}/cancel.")]
    public Task<IActionResult> Cancel(int id) => ClosePending(id, RequestStatus.Cancelled);

    private async Task<IActionResult> ClosePending(int id, string newStatus)
    {
        var request = await _db.DonationRequests.Include(r => r.Donation).FirstOrDefaultAsync(r => r.Id == id);
        if (request is null) return NotFound(new { message = "Request not found" });

        if (await _db.CharityIdAsync(User.GetUserId()) != request.CharityId) return Forbidden();

        if (request.Status != RequestStatus.Pending)
            return Conflict(new { message = $"Only Pending requests can be changed (status: {request.Status})" });

        request.Status = newStatus;

        // لو مفيش طلبات معلقة تانية، التبرع يرجع Available لكل الجمعيات
        var donation = request.Donation;
        var hasOtherPending = await _db.DonationRequests
            .AnyAsync(r => r.DonationId == donation.Id && r.Id != id && r.Status == RequestStatus.Pending);
        if (!hasOtherPending && donation.Status == DonationStatus.Requested)
            donation.Status = DonationStatus.Available;

        await _db.SaveChangesAsync();

        // المطعم يتبلّغ بالرفض بس، مش بإلغاء الجمعية لطلبها
        if (newStatus == RequestStatus.Rejected)
        {
            await _notify.CharityDeclinedAsync(donation.Id, request.CharityId);
            await _db.SaveChangesAsync();
        }

        return Ok(await _db.DonationRequests.AsNoTracking().Where(r => r.Id == id).Select(ToDto).FirstAsync());
    }
}