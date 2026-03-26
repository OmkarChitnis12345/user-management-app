using Microsoft.EntityFrameworkCore;
using UserManagement.API.Data;
using UserManagement.API.DTOs;
using UserManagement.API.Models;

namespace UserManagement.API.Services;

public class UserService(AppDbContext db) : IUserService
{
    // ── Map entity -> DTO ──────────────────────────────────────────────────
    private static UserDto ToDto(User u) => new()
    {
        Id = u.Id,
        FirstName = u.FirstName,
        LastName = u.LastName,
        Email = u.Email,
        Phone = u.Phone,
        Role = u.Role,
        Department = u.Department,
        Status = u.Status,
        CreatedAt = u.CreatedAt.ToString("yyyy-MM-dd"),
        UpdatedAt = u.UpdatedAt?.ToString("yyyy-MM-dd")
    };

    // ── Get all (search / filter / sort / paginate) ────────────────────────
    public async Task<PagedResult<UserDto>> GetAllAsync(UserQueryDto query)
    {
        var q = db.Users.AsQueryable();

        if (!string.IsNullOrWhiteSpace(query.Search))
        {
            var s = query.Search.Trim().ToLower();
            q = q.Where(u =>
                u.FirstName.ToLower().Contains(s) ||
                u.LastName.ToLower().Contains(s) ||
                u.Email.ToLower().Contains(s) ||
                (u.Department != null && u.Department.ToLower().Contains(s)));
        }

        if (!string.IsNullOrWhiteSpace(query.Status))
            q = q.Where(u => u.Status == query.Status);

        if (!string.IsNullOrWhiteSpace(query.Role))
            q = q.Where(u => u.Role == query.Role);

        if (!string.IsNullOrWhiteSpace(query.Department))
            q = q.Where(u => u.Department == query.Department);

        q = query.SortBy.ToLower() switch
        {
            "firstname" => query.SortDir == "asc" ? q.OrderBy(u => u.FirstName) : q.OrderByDescending(u => u.FirstName),
            "lastname" => query.SortDir == "asc" ? q.OrderBy(u => u.LastName) : q.OrderByDescending(u => u.LastName),
            "email" => query.SortDir == "asc" ? q.OrderBy(u => u.Email) : q.OrderByDescending(u => u.Email),
            "role" => query.SortDir == "asc" ? q.OrderBy(u => u.Role) : q.OrderByDescending(u => u.Role),
            "department" => query.SortDir == "asc" ? q.OrderBy(u => u.Department) : q.OrderByDescending(u => u.Department),
            "status" => query.SortDir == "asc" ? q.OrderBy(u => u.Status) : q.OrderByDescending(u => u.Status),
            _ => query.SortDir == "asc" ? q.OrderBy(u => u.CreatedAt) : q.OrderByDescending(u => u.CreatedAt),
        };

        var totalCount = await q.CountAsync();

        var pageSize = Math.Clamp(query.PageSize, 1, 100);
        var page = Math.Max(query.Page, 1);

        var items = await q
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(u => ToDto(u))
            .ToListAsync();

        return new PagedResult<UserDto>
        {
            Items = items,
            TotalCount = totalCount,
            Page = page,
            PageSize = pageSize
        };
    }

    // ── Get by ID ──────────────────────────────────────────────────────────
    public async Task<UserDto?> GetByIdAsync(int id)
    {
        var user = await db.Users.FirstOrDefaultAsync(u => u.Id == id);
        return user is null ? null : ToDto(user);
    }

    // ── Create ─────────────────────────────────────────────────────────────
    public async Task<UserDto> CreateAsync(CreateUserDto dto)
    {
        var user = new User
        {
            FirstName = dto.FirstName.Trim(),
            LastName = dto.LastName.Trim(),
            Email = dto.Email.Trim().ToLower(),
            Phone = dto.Phone?.Trim(),
            Role = dto.Role,
            Department = dto.Department?.Trim(),
            Status = dto.Status,
            CreatedAt = DateTime.UtcNow
        };

        db.Users.Add(user);
        await db.SaveChangesAsync();
        return ToDto(user);
    }

    // ── Update ─────────────────────────────────────────────────────────────
    public async Task<UserDto?> UpdateAsync(int id, UpdateUserDto dto)
    {
        var user = await db.Users.FirstOrDefaultAsync(u => u.Id == id);
        if (user is null) return null;

        user.FirstName = dto.FirstName.Trim();
        user.LastName = dto.LastName.Trim();
        user.Email = dto.Email.Trim().ToLower();
        user.Phone = dto.Phone?.Trim();
        user.Role = dto.Role;
        user.Department = dto.Department?.Trim();
        user.Status = dto.Status;
        user.UpdatedAt = DateTime.UtcNow;

        await db.SaveChangesAsync();
        return ToDto(user);
    }

    // ── Delete (soft delete — sets IsDeleted = true) ───────────────────────
    public async Task<bool> DeleteAsync(int id)
    {
        var user = await db.Users.FirstOrDefaultAsync(u => u.Id == id);
        if (user is null) return false;

        user.IsDeleted = true;
        user.DeletedAt = DateTime.UtcNow;
        user.UpdatedAt = DateTime.UtcNow;

        await db.SaveChangesAsync();
        return true;
    }

    // ── Email exists check ─────────────────────────────────────────────────
    public async Task<bool> EmailExistsAsync(string email, int? excludeId = null)
    {
        var normalised = email.Trim().ToLower();
        return await db.Users.AnyAsync(u =>
            u.Email == normalised && (excludeId == null || u.Id != excludeId));
    }
}