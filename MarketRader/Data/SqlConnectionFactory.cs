using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;

namespace MarketRader.Data
{
    public class SqlConnectionFactory
    {
        private readonly string _connectionString;
        /*Get the database connection string from appsettings.json*/

        public SqlConnectionFactory(IConfiguration configuration)
        {
            _connectionString = configuration.GetConnectionString("DefaultConnection")
                ?? throw new InvalidOperationException("Database connection string was not found.");
        }

        //Create a new SQL Server connection.
        public SqlConnection CreateConnection()
        {
            return new SqlConnection(_connectionString);
        }
    }
}