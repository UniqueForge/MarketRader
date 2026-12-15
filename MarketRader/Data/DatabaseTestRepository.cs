using Microsoft.Data.SqlClient;
using Microsoft.Data.SqlClient.Diagnostics;

namespace MarketRader.Data
{
    public class DatabaseTestRepository
    {
        private readonly SqlConnectionFactory _connectionFactory;

        //RECIEVE THE SQL CONNECTION FACTORY
        public DatabaseTestRepository(SqlConnectionFactory connectionFactory)
        {
            _connectionFactory = connectionFactory;

        }

        //open the database and read one test record.
        public async Task<string> GetDatabaseTestRecordAsync()
        {
            using SqlConnection connection = _connectionFactory.CreateConnection();
            await connection.OpenAsync();
            string query = "SELECT TOP (1) * FROM Categories";
            using SqlCommand command = new SqlCommand(query, connection);
            using SqlDataReader reader = await command.ExecuteReaderAsync();

            if (await reader.ReadAsync())
            {
                return $"{reader.GetName(0)}: {reader.GetValue(0)}";
            }
           
            return "Connection successful, but no category record was found.";
        }
    }
}
