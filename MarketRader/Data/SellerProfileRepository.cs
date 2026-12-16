using MarketRader.Models;
using Microsoft.Data.SqlClient;
namespace MarketRader.Data
{
    public class SellerProfileRepository
    {
        private readonly SqlConnectionFactory _connectionFactory;
        public SellerProfileRepository(SqlConnectionFactory connectionFactory)
        {
            _connectionFactory = connectionFactory;
        }
        //get a seller profile using the signed-in user's UserId.

        public async Task<SellerProfile?> GetByUserIdAsync(int userId)
        {
            const string sql = @"
SELECT SellerProfileId, UserId, DisplayName, ContactPhone, Area, CreatedAt FROM dbo.SellerProfiles WHERE UserId = @UserId;";

            await using var connection = _connectionFactory.CreateConnection();
            await using var command = new SqlCommand(sql, connection);

            command.Parameters.Add("@UserId", System.Data.SqlDbType.Int).Value = userId;
            await connection.OpenAsync();
            await using var reader = await command.ExecuteReaderAsync();

            if (!await reader.ReadAsync())
            {
                return null;
            }
            return new SellerProfile
            {
                SellerProfileId = reader.GetInt32(reader.GetOrdinal("SellerProfileId")),
                UserId = reader.GetInt32(reader.GetOrdinal("UserId")),
                DisplayName = reader.GetString(reader.GetOrdinal("DisplayName")),
                ContactPhone = reader.IsDBNull(reader.GetOrdinal("ContactPhone")) ? null : reader.GetString(reader.GetOrdinal("ContactPhone")),
                Area = reader.IsDBNull(reader.GetOrdinal("Area")) ? null : reader.GetString(reader.GetOrdinal("Area")),
                CreatedAt = reader.GetDateTime(reader.GetOrdinal("CreatedAt"))
            };

        }

        //create a new seller profile
        public async Task<int> CreateAsync(SellerProfile profile)
        {
            const string sql = @"
INSERT INTO dbo.SellerProfiles (UserId, DisplayName, ContactPhone, Area) OUTPUT INSERTED.SellerProfileId, INSERTED.CreatedAt
VALUES (@UserId, @DisplayName, @ContactPhone, @Area);";
            await using var connection = _connectionFactory.CreateConnection();
            await using var command = new SqlCommand(sql, connection);
            command.Parameters.Add("@UserId", System.Data.SqlDbType.Int).Value = profile.UserId;
            command.Parameters.Add("@DisplayName", System.Data.SqlDbType.NVarChar, 100).Value = profile.DisplayName;
            command.Parameters.Add("@ContactPhone", System.Data.SqlDbType.NVarChar, 20).Value = (object?)profile.ContactPhone ?? DBNull.Value;
            command.Parameters.Add("@Area", System.Data.SqlDbType.NVarChar, 150).Value = (object?)profile.Area ?? DBNull.Value;

            await connection.OpenAsync();
            await using var reader = await command.ExecuteReaderAsync();
            if (!await reader.ReadAsync())
            {
                throw new InvalidOperationException("The seller profile could not be created.");
            }

            profile.SellerProfileId = reader.GetInt32(0);
            profile.CreatedAt = reader.GetDateTime(1);
            return profile.SellerProfileId;
        }

        //update an existing seller profiles using its owner's UserId
        public async Task<bool> UpdateAsync(SellerProfile profile)
        {
            const string sql = @"
UPDATE dbo.SellerProfiles SET
DisplayName = @DisplayName,
ContactPhone = @ContactPhone,
Area = @Area
WHERE UserId = @UserId;";
            await using var connection = _connectionFactory.CreateConnection();
            await using var command = new SqlCommand(sql, connection);
            command.Parameters.Add("@UserId", System.Data.SqlDbType.Int).Value = profile.UserId;
            command.Parameters.Add("@DisplayName", System.Data.SqlDbType.NVarChar, 100).Value = profile.DisplayName;

            command.Parameters.Add("@ContactPhone", System.Data.SqlDbType.NVarChar, 20).Value = (object?)profile.ContactPhone ?? DBNull.Value;
            command.Parameters.Add("@Area", System.Data.SqlDbType.NVarChar, 150).Value = (object?)profile.Area ?? DBNull.Value;
            await connection.OpenAsync();
            int rowsAffected = await command.ExecuteNonQueryAsync();
            return rowsAffected > 0;
        }
    }
}
