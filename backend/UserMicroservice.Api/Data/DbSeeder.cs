using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using UserMicroservice.Api.Models;

namespace UserMicroservice.Api.Data;

public static class DbSeeder
{
    public static async Task SeedAsync(IServiceProvider serviceProvider)
    {
        var db = serviceProvider.GetRequiredService<AppDbContext>();
        var passwordHasher = serviceProvider.GetRequiredService<IPasswordHasher<AppUser>>();

        if (await db.Users.AnyAsync())
        {
            return;
        }

        var admin = new AppUser
        {
            FullName = "Quản trị viên",
            Username = "admin",
            Role = "Admin",
            IsActive = true
        };
        admin.PasswordHash = passwordHasher.HashPassword(admin, "Admin@123");

        var user = new AppUser
        {
            FullName = "Người dùng thường",
            Username = "user",
            Role = "User",
            IsActive = true
        };
        user.PasswordHash = passwordHasher.HashPassword(user, "User@123");

        db.Users.AddRange(admin, user);
        await db.SaveChangesAsync();
    }
}
