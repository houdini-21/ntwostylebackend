// Services/ServiceData.cs
using Microsoft.Extensions.Configuration;
using System.Data;
using Microsoft.Data.SqlClient;
using System.Threading.Tasks;

using Newtonsoft.Json;
using APIProcedimientos.Services;
using System.Dynamic;
using APIProcedimientos.Helpers;
using System.Diagnostics;
using System.Xml.Linq;
using System;

public class ServiceData : IServiceData
{
    private readonly IConfiguration _configuration;
    private readonly string _connectionString;

    public ServiceData(IConfiguration configuration)
    {
        _configuration = configuration;
        _connectionString = Environment.GetEnvironmentVariable("DB_CONNECTION_STRING")
            ?? _configuration.GetConnectionString("DefaultConnection")
            ?? throw new InvalidOperationException("No se encontró la cadena de conexión de base de datos.");
    }
    public async Task<dynamic> SPServices(dynamic payload, String sp)
    {

        using (var connection = new SqlConnection(_connectionString))
        using (var command = new SqlCommand("SP_IniciarSesion", connection)) // Siempre ejecuta SP_admin
        {
            command.CommandType = CommandType.StoredProcedure;

            if (payload != null)
            {
                command.Parameters.AddWithValue("@data", JsonConvert.SerializeObject(payload));
            }
            await connection.OpenAsync();

            try
            {
                // Ejecutar y obtener el resultado en formato JSON
                var result = await command.ExecuteScalarAsync();
                return result?.ToString();
            }
            catch (Exception ex)
            {
                return new { error = true, message = "Error en la operación de base de datos", details = ex.Message };
            }
            finally
            {
                await connection.CloseAsync();
            }
        }
    }

    public async Task<object> SPServices(object payload = null, string spName = null, string process = null, string extraParam = null, HttpContext context = null, string typeSP = null)
    {
        string uid = JWTHelper.GetUidFromJwtToken(context);
        if (uid == null)
            return new { error = true, message = "Usuario no autenticado" };

        using (var connection = new SqlConnection(_connectionString))
        using (var command = new SqlCommand("SP_admin", connection)) // Siempre ejecuta SP_admin
        {
            command.CommandType = CommandType.StoredProcedure;

            // Convertir el payload a JSON y pasarlo como parámetro
            if (payload != null)
            {
                command.Parameters.AddWithValue("@data", JsonConvert.SerializeObject(payload));
            }

            // Pasar el proceso
            if (!string.IsNullOrEmpty(process))
            {
                command.Parameters.AddWithValue("@process", process);
            }

            // Pasar el UID del usuario autenticado
            command.Parameters.AddWithValue("@user_id", uid);

            // Pasar el nombre del procedimiento (spName) como parámetro interno
            if (!string.IsNullOrEmpty(spName))
            {
                command.Parameters.AddWithValue("@SPName", spName);
            }

            // Pasar el nombre de la tabla
            if (!string.IsNullOrEmpty(extraParam))
            {
                command.Parameters.AddWithValue("@Table", extraParam);
            }

            // Pasar el tipo de SP
            if (!string.IsNullOrEmpty(typeSP))
            {
                command.Parameters.AddWithValue("@TypeSP", typeSP);
            }

            await connection.OpenAsync();

            try
            {
                // Ejecutar y obtener el resultado en formato JSON
                var result = await command.ExecuteScalarAsync();
                return result?.ToString();
            }
            catch (Exception ex)
            {
                return new { error = true, message = "Error en la operación de base de datos", details = ex.Message };
            }
            finally
            {
                await connection.CloseAsync();
            }
        }
    }



}
