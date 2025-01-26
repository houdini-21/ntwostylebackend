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

    public async Task<object> SPServices(object payload = null, string spName = null, string process = null, string extraParam = null, HttpContext context = null, string typeSP = null)
    {
        using (var command = new SqlCommand(spName ?? "DefaultStoredProcedure", _connection))  // Usar un procedimiento predeterminado si spName es nulo
        {
            command.CommandType = CommandType.StoredProcedure;

            // Si el parámetro payload no es nulo, se agrega al comando
            if (payload != null)
            {
                command.Parameters.AddWithValue("@data", JsonConvert.SerializeObject(payload));
            }

            // Si el parámetro process no es nulo, se agrega al comando
            if (!string.IsNullOrEmpty(process))
            {
                command.Parameters.AddWithValue("@process", process);
            }

            // Si extraParam no es nulo, se agrega al comando
            if (!string.IsNullOrEmpty(extraParam))
            {
                command.Parameters.AddWithValue("@table", extraParam);
            }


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
