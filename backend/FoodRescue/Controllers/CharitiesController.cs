using FoodRescue.Data;
using FoodRescue.DTOs;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace FoodRescue.Controllers;

[ApiController]
[Route("api/charities")]
[Authorize]
public class CharitiesController(FoodRescueContext db) : ControllerBase
{
    private static readonly System.Linq.Expressions.Expression<Func<FoodRescue.Models.Charity, CharityDto>> ToDto =
        c => new CharityDto
        {
            Id = c.Id,
            Name = c.Name,
            City = c.City,
            Address = c.Address,
            Latitude = c.Latitude,
            Longitude = c.Longitude,
            Capacity = c.Capacity,
            CurrentDemand = c.CurrentDemand
        };

    // GET /api/charities?city=Cairo
    [HttpGet]
    public async Task<ActionResult<List<CharityDto>>> GetAll([FromQuery] string? city)
    {
        var query = db.Charities.AsNoTracking().AsQueryable();
        if (!string.IsNullOrWhiteSpace(city))
            query = query.Where(c => c.City == city);

        return Ok(await query.OrderBy(c => c.Name).Select(ToDto).ToListAsync());
    }

    // GET /api/charities/3
    [HttpGet("{id:int}")]
    public async Task<ActionResult<CharityDto>> GetById(int id)
    {
        var dto = await db.Charities.AsNoTracking().Where(c => c.Id == id).Select(ToDto).FirstOrDefaultAsync();
        return dto is null ? NotFound(new { message = "Charity not found" }) : Ok(dto);
    }
}