using Microsoft.EntityFrameworkCore;
using UserManagement.API.Models;

namespace UserManagement.API.Data;

public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
    public DbSet<User> Users => Set<User>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<User>(entity =>
        {
            // ✅ Match the schema created by SQL Script 02
            entity.ToTable("Users", schema: "app");

            entity.HasKey(u => u.Id);

            entity.Property(u => u.FirstName).IsRequired().HasMaxLength(100);
            entity.Property(u => u.LastName).IsRequired().HasMaxLength(100);
            entity.Property(u => u.Email).IsRequired().HasMaxLength(255);
            entity.Property(u => u.Phone).HasMaxLength(20);
            entity.Property(u => u.Role).IsRequired().HasMaxLength(50).HasDefaultValue("User");
            entity.Property(u => u.Department).HasMaxLength(100);
            entity.Property(u => u.Status).IsRequired().HasMaxLength(20).HasDefaultValue("Active");
            entity.Property(u => u.CreatedAt).HasDefaultValueSql("SYSUTCDATETIME()");
            entity.Property(u => u.IsDeleted).HasDefaultValue(false);
            entity.Property(u => u.CreatedBy).HasMaxLength(100);
            entity.Property(u => u.UpdatedBy).HasMaxLength(100);

            entity.HasIndex(u => u.Email).IsUnique();

            // ✅ Global filter — EF Core will NEVER return soft-deleted rows
            entity.HasQueryFilter(u => !u.IsDeleted);
        });
    }
}