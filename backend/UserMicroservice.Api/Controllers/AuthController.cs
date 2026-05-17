using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using UserMicroservice.Api.Data;
using UserMicroservice.Api.Dtos;
using UserMicroservice.Api.Models;
using UserMicroservice.Api.Services;

namespace UserMicroservice.Api.Controllers;

[ApiController]
[Route("api/auth")]
public class AuthController : ControllerBase
{
    private readonly AppDbContext _db;
    private readonly IPasswordHasher<AppUser> _passwordHasher;
    private readonly IJwtTokenService _jwtTokenService;

    public AuthController(
        AppDbContext db,
        IPasswordHasher<AppUser> passwordHasher,
        IJwtTokenService jwtTokenService)
    {
        _db = db;
        _passwordHasher = passwordHasher;
        _jwtTokenService = jwtTokenService;
    }

    [HttpPost("login")]
    public async Task<ActionResult<AuthResponseDto>> Login([FromBody] LoginRequestDto request)
    {
        var user = await _db.Users.FirstOrDefaultAsync(x => x.Username == request.Username);
        if (user is null || !user.IsActive)
        {
            return Unauthorized(new { message = "Tài khoản không tồn tại hoặc đã bị khóa." });
        }

        var verifyResult = _passwordHasher.VerifyHashedPassword(user, user.PasswordHash, request.Password);
        if (verifyResult == PasswordVerificationResult.Failed)
        {
            return Unauthorized(new { message = "Sai tên đăng nhập hoặc mật khẩu." });
        }

        return Ok(new AuthResponseDto
        {
            Token = _jwtTokenService.GenerateToken(user),
            User = ToDto(user)
        });
    }

    [Authorize]
    [HttpGet("me")]
    public async Task<ActionResult<UserDto>> Me()
    {
        var userIdText = User.FindFirstValue("userId");
        if (!int.TryParse(userIdText, out var userId))
        {
            return Unauthorized(new { message = "Token không hợp lệ." });
        }

        var user = await _db.Users.FindAsync(userId);
        if (user is null)
        {
            return NotFound(new { message = "Không tìm thấy người dùng." });
        }

        return Ok(ToDto(user));
    }

    private static UserDto ToDto(AppUser user) => new()
    {
        Id = user.Id,
        FullName = user.FullName,
        Username = user.Username,
        Role = user.Role,
        IsActive = user.IsActive
    };
}
