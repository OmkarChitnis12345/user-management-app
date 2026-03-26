using System.ComponentModel.DataAnnotations;

namespace UserManagement.API.DTOs;

// ── Request DTOs ──────────────────────────────────────────────────────────────

public class CreateUserDto
{
    [Required(ErrorMessage = "First name is required")]
    [MaxLength(100, ErrorMessage = "First name cannot exceed 100 characters")]
    public string FirstName { get; set; } = string.Empty;

    [Required(ErrorMessage = "Last name is required")]
    [MaxLength(100, ErrorMessage = "Last name cannot exceed 100 characters")]
    public string LastName { get; set; } = string.Empty;

    [Required(ErrorMessage = "Email is required")]
    [EmailAddress(ErrorMessage = "Invalid email address")]
    [MaxLength(255, ErrorMessage = "Email cannot exceed 255 characters")]
    public string Email { get; set; } = string.Empty;

    [Phone(ErrorMessage = "Invalid phone number")]
    [MaxLength(20)]
    public string? Phone { get; set; }

    [Required]
    [RegularExpression("^(Admin|Manager|User|Viewer)$",
        ErrorMessage = "Role must be one of: Admin, Manager, User, Viewer")]
    public string Role { get; set; } = "User";

    [MaxLength(100)]
    public string? Department { get; set; }

    [RegularExpression("^(Active|Inactive)$",
        ErrorMessage = "Status must be Active or Inactive")]
    public string Status { get; set; } = "Active";
}

public class UpdateUserDto
{
    [Required(ErrorMessage = "First name is required")]
    [MaxLength(100)]
    public string FirstName { get; set; } = string.Empty;

    [Required(ErrorMessage = "Last name is required")]
    [MaxLength(100)]
    public string LastName { get; set; } = string.Empty;

    [Required(ErrorMessage = "Email is required")]
    [EmailAddress(ErrorMessage = "Invalid email address")]
    [MaxLength(255)]
    public string Email { get; set; } = string.Empty;

    [Phone]
    [MaxLength(20)]
    public string? Phone { get; set; }

    [Required]
    [RegularExpression("^(Admin|Manager|User|Viewer)$")]
    public string Role { get; set; } = "User";

    [MaxLength(100)]
    public string? Department { get; set; }

    [RegularExpression("^(Active|Inactive)$")]
    public string Status { get; set; } = "Active";
}

// ── Response DTO ──────────────────────────────────────────────────────────────

public class UserDto
{
    public int Id { get; set; }
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string FullName => $"{FirstName} {LastName}";
    public string Email { get; set; } = string.Empty;
    public string? Phone { get; set; }
    public string Role { get; set; } = string.Empty;
    public string? Department { get; set; }
    public string Status { get; set; } = string.Empty;
    public string CreatedAt { get; set; } = string.Empty;
    public string? UpdatedAt { get; set; }
}

// ── Query / Filter DTO ────────────────────────────────────────────────────────

public class UserQueryDto
{
    public string? Search { get; set; }
    public string? Role { get; set; }
    public string? Status { get; set; }
    public string? Department { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 50;
    public string SortBy { get; set; } = "createdAt";
    public string SortDir { get; set; } = "desc";
}

public class PagedResult<T>
{
    public List<T> Items { get; set; } = [];
    public int TotalCount { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
    public int TotalPages => (int)Math.Ceiling((double)TotalCount / PageSize);
}
