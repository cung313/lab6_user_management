using UserMicroservice.Api.Models;

namespace UserMicroservice.Api.Services;

public interface IJwtTokenService
{
    string GenerateToken(AppUser user);
}
