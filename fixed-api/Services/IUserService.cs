using UserManagement.API.DTOs;

namespace UserManagement.API.Services;

public interface IUserService
{
    Task<PagedResult<UserDto>> GetAllAsync(UserQueryDto query);
    Task<UserDto?> GetByIdAsync(int id);
    Task<UserDto> CreateAsync(CreateUserDto dto);
    Task<UserDto?> UpdateAsync(int id, UpdateUserDto dto);
    Task<bool> DeleteAsync(int id);
    Task<bool> EmailExistsAsync(string email, int? excludeId = null);
}
