using Microsoft.AspNetCore.Mvc;
using UserManagement.API.DTOs;
using UserManagement.API.Models;
using UserManagement.API.Services;

namespace UserManagement.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Produces("application/json")]
public class UsersController(IUserService userService) : ControllerBase
{
    // ── GET /api/users ─────────────────────────────────────────────────────
    /// <summary>Get all users with optional search, filter, sort and pagination</summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<PagedResult<UserDto>>), 200)]
    public async Task<IActionResult> GetAll([FromQuery] UserQueryDto query)
    {
        var result = await userService.GetAllAsync(query);
        return Ok(ApiResponse<PagedResult<UserDto>>.Ok(result));
    }

    // ── GET /api/users/{id} ────────────────────────────────────────────────
    /// <summary>Get a user by ID</summary>
    [HttpGet("{id:int}")]
    [ProducesResponseType(typeof(ApiResponse<UserDto>), 200)]
    [ProducesResponseType(404)]
    public async Task<IActionResult> GetById(int id)
    {
        var user = await userService.GetByIdAsync(id);
        if (user is null)
            return NotFound(ApiResponse<UserDto>.Fail($"User with ID {id} not found."));

        return Ok(ApiResponse<UserDto>.Ok(user));
    }

    // ── POST /api/users ────────────────────────────────────────────────────
    /// <summary>Create a new user</summary>
    [HttpPost]
    [ProducesResponseType(typeof(ApiResponse<UserDto>), 201)]
    [ProducesResponseType(400)]
    [ProducesResponseType(409)]
    public async Task<IActionResult> Create([FromBody] CreateUserDto dto)
    {
        if (!ModelState.IsValid)
        {
            var errors = ModelState.Values
                .SelectMany(v => v.Errors)
                .Select(e => e.ErrorMessage)
                .ToList();
            return BadRequest(ApiResponse<UserDto>.Fail("Validation failed.", errors));
        }

        if (await userService.EmailExistsAsync(dto.Email))
            return Conflict(ApiResponse<UserDto>.Fail($"Email '{dto.Email}' is already registered."));

        var created = await userService.CreateAsync(dto);
        return CreatedAtAction(
            nameof(GetById),
            new { id = created.Id },
            ApiResponse<UserDto>.Ok(created, "User created successfully."));
    }

    // ── PUT /api/users/{id} ────────────────────────────────────────────────
    /// <summary>Update an existing user</summary>
    [HttpPut("{id:int}")]
    [ProducesResponseType(typeof(ApiResponse<UserDto>), 200)]
    [ProducesResponseType(400)]
    [ProducesResponseType(404)]
    [ProducesResponseType(409)]
    public async Task<IActionResult> Update(int id, [FromBody] UpdateUserDto dto)
    {
        if (!ModelState.IsValid)
        {
            var errors = ModelState.Values
                .SelectMany(v => v.Errors)
                .Select(e => e.ErrorMessage)
                .ToList();
            return BadRequest(ApiResponse<UserDto>.Fail("Validation failed.", errors));
        }

        if (await userService.EmailExistsAsync(dto.Email, excludeId: id))
            return Conflict(ApiResponse<UserDto>.Fail($"Email '{dto.Email}' is already in use by another user."));

        var updated = await userService.UpdateAsync(id, dto);
        if (updated is null)
            return NotFound(ApiResponse<UserDto>.Fail($"User with ID {id} not found."));

        return Ok(ApiResponse<UserDto>.Ok(updated, "User updated successfully."));
    }

    // ── DELETE /api/users/{id} ─────────────────────────────────────────────
    /// <summary>Delete a user</summary>
    [HttpDelete("{id:int}")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    [ProducesResponseType(404)]
    public async Task<IActionResult> Delete(int id)
    {
        var deleted = await userService.DeleteAsync(id);
        if (!deleted)
            return NotFound(ApiResponse<object>.Fail($"User with ID {id} not found."));

        return Ok(ApiResponse<object>.Ok(null, "User deleted successfully."));
    }
}
