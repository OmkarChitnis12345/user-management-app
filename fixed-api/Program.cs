using Microsoft.EntityFrameworkCore;
using UserManagement.API.Data;
using UserManagement.API.Middleware;
using UserManagement.API.Services;

var builder = WebApplication.CreateBuilder(args);

// ── Services ───────────────────────────────────────────────────────────────

builder.Services.AddControllers()
    .AddJsonOptions(opts =>
    {
        opts.JsonSerializerOptions.PropertyNamingPolicy = System.Text.Json.JsonNamingPolicy.CamelCase;
    });

// EF Core + SQL Server
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlServer(
        builder.Configuration.GetConnectionString("DefaultConnection"),
        sqlOptions => sqlOptions.EnableRetryOnFailure()
    ));

// Application services
builder.Services.AddScoped<IUserService, UserService>();

// Swagger / OpenAPI
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new()
    {
        Title = "UserManagement API",
        Version = "v1",
        Description = "REST API for managing users — pairs with React UserHub frontend"
    });
});

// CORS — allow React dev server (both http and https)
builder.Services.AddCors(options =>
{
    options.AddPolicy("ReactApp", policy =>
    {
        policy
            .WithOrigins(
                "http://localhost:5173",   // Vite default (http)
                "https://localhost:5173",  // Vite default (https)
                "http://localhost:3000",   // CRA fallback
                "https://localhost:3000"
            )
            .AllowAnyHeader()
            .AllowAnyMethod();
    });
});

// ── Build ──────────────────────────────────────────────────────────────────

var app = builder.Build();

// ── Middleware pipeline ────────────────────────────────────────────────────

app.UseMiddleware<ExceptionMiddleware>();

// Ensure database is created/migrated on startup (dev-friendly).
// This matches the provided EF Core migrations and the SQL scripts' `app` schema layout.
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    db.Database.Migrate();
}

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI(c =>
    {
        c.SwaggerEndpoint("/swagger/v1/swagger.json", "UserManagement API v1");
        c.RoutePrefix = string.Empty; // Swagger UI at root: http://localhost:5001/
    });
}

// NOTE: UseHttpsRedirection is intentionally commented out during development.
// If you are running the API over plain HTTP (http://localhost:5001), keep this commented.
// Uncomment it only when deploying to production with a valid TLS certificate.
// app.UseHttpsRedirection();

app.UseCors("ReactApp");
app.UseAuthorization();
app.MapControllers();

app.Run();
