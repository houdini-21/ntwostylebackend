// Services/ServiceData.cs
using Microsoft.Extensions.Configuration;
using System.Data;
using Microsoft.Data.SqlClient;
using System.Threading.Tasks;

using Newtonsoft.Json;
using APIProcedimientos.Services;
using System.Dynamic;

public class ServiceData : IServiceData
{
    private readonly IConfiguration _configuration;
    private readonly SqlConnection _connection;

    public ServiceData(IConfiguration configuration)
    {
        _configuration = configuration;
        _connection = new SqlConnection(_configuration.GetConnectionString("DefaultConnection"));
    }

    public async Task<object> SPServices(object payload, string spName, string process, string extraParam, HttpContext context, string typeSP)
    {
        using (var command = new SqlCommand(spName, _connection))
        {
            command.CommandType = CommandType.StoredProcedure;

            // Agregar los parámetros necesarios
            command.Parameters.AddWithValue("@data", JsonConvert.SerializeObject(payload));
            command.Parameters.AddWithValue("@process", process);
            command.Parameters.AddWithValue("@table", extraParam);

            await _connection.OpenAsync();

            try
            {
                // Ejecutar y obtener el resultado como string (ya en formato JSON)
                var result = await command.ExecuteScalarAsync();

                // Devolver el resultado directamente sin deserializar
                return result?.ToString();
            }
            catch (Exception ex)
            {
                return new { error = true, message = "Error en la operación de base de datos", details = ex.Message };
            }
            finally
            {
                await _connection.CloseAsync();
            }
        }
    }

}
