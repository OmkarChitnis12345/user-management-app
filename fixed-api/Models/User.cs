using System.ComponentModel.DataAnnotations;

namespace UserManagement.API.Models;

public class User
{
    public int Id { get; set; }

    [Required, MaxLength(100)]
    public string FirstName { get; set; } = string.Empty;

    [Required, MaxLength(100)]
    public string LastName { get; set; } = string.Empty;

    [Required, MaxLength(255), EmailAddress]
    public string Email { get; set; } = string.Empty;

    [MaxLength(20)]
    public string? Phone { get; set; }

    [Required, MaxLength(50)]
    public string Role { get; set; } = "User";

    [MaxLength(100)]
    public string? Department { get; set; }

    [Required, MaxLength(20)]
    public string Status { get; set; } = "Active";

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Audit fields — match app.Users table from SQL scripts
    public string? CreatedBy { get; set; }
    public string? UpdatedBy { get; set; }

    // Soft-delete support — match IsDeleted/DeletedAt columns in app.Users
    public bool IsDeleted { get; set; } = false;
    public DateTime? DeletedAt { get; set; }
}