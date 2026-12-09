using Microsoft.Data.SqlClient;

namespace Banquillo.Api;

public class Db(IConfiguration config)
{
    public async Task<SqlConnection> OpenAsync()
    {
        var connection = new SqlConnection(config.GetConnectionString("Banquillo"));
        await connection.OpenAsync();
        return connection;
    }
}
