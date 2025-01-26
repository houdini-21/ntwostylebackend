PRIMER PASO ES CREAR UN PROYECTO EN ASP.NET CORE 7
LUEGO DE ESTO ES NECESARIO AGREGAR LA DEFAULT CONNECTION EN NUESTRA APPSETTING
TENEMOS QUE AGREGAR LAS CARPETAS SERVICES, DTOS(REQUEST)
EN NUESTRO PROGRAM.CS ES NECESARIO AGREGAR ESTO: builder.Services.AddScoped<IServiceData, ServiceData>();
TENER EN CUENTA QUE HAY QUE INSTALAR LOS PAQUETES NUGETS DE Newtonsoft.Json, Microsoft.EntityFrameworkCore.SqlServer, Microsoft.Data.SqlClient, Microsoft.AspNetCore.OpenApi
ESTRUCTURA BASICA DEL ARCHIVO ISERVICE DATA:     
namespace APIProcedimientos.Services
{
    public interface IServiceData
    {
        Task<object> SPServices(object payload, string spName, string process, string extraParam, HttpContext context, string typeSP);
    }
}

Y EL SERVICE DATA: 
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

            await _connection.OpenAsync();

            try
            {
                // Ejecutar y obtener el resultado como string (ya en formato JSON)
                var result = await command.ExecuteScalarAsync();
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

3 FUNCIONES IMPORTANTES EN SQL 

/****** Object:  StoredProcedure [dbo].[SP_Paginacion]    Script Date: 10/13/2023 10:41:28 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[SP_Paginacion]
    @Pagina int ,
    @spQuery NVARCHAR(MAX),
    @result nvarchar(MAX) OUTPUT,
    @orden NVARCHAR(MAX) = '1',
    @paginas INT = 0
AS
BEGIN
    if(@Pagina < 1 ) SET @Pagina = 1


    DECLARE @sql nvarchar(MAX),
            @RegistrosPorPagina int = 80,
            @nRows INT
    DECLARE @data NVARCHAR(max);

    IF(@paginas <> 0)
    BEGIN
        set @RegistrosPorPagina = @paginas
    END

    IF @orden IS NULL
    SET @orden = '1'

    DECLARE @sFrom int = (select (CHARINDEX('FROM ',@spQuery)))
    DECLARE @sF int = (select LEN(@spQuery))

    SET @sql = CONCAT(' set @total = (select count(1) from (',@spQuery,') as dt)')
    EXECUTE sp_executesql @sql, N'@total int OUTPUT', @total = @nRows OUTPUT

    SET @sql = concat( 'SET @retvalOUT = (',@spQuery , ' ORDER BY ', @orden ,' OFFSET (', @Pagina, ' - 1) * ', @RegistrosPorPagina ,' ROWS FETCH NEXT ' , @RegistrosPorPagina, ' ROWS ONLY FOR JSON PATH, INCLUDE_NULL_VALUES)');
    --print(@sql)
    EXECUTE sp_executesql @sql, N'@retvalOUT NVARCHAR(MAX) OUTPUT', @retvalOUT = @data OUTPUT

    SET @result = (SELECT 
        result = json_query(@data),
        Rows = @nRows,
        Paginas = (((@nRows - 1) / @RegistrosPorPagina) + 1)
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
    )
END
GO

/****** Object:  UserDefinedFunction [dbo].[gPayload]    Script Date: 10/3/2023 3:57:52 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

                CREATE function [dbo].[gPayload](@json varchar(max),@value varchar(max) )returns varchar(max)
                as begin
	                declare @result as VARCHAR(max)
                    SET @result = ISNULL((SELECT  JSON_VALUE(@json, @value)),null)

                    return (@result)
                end
GO

/****** Object:  UserDefinedFunction [dbo].[SPResponse]    Script Date: 10/3/2023 3:57:52 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER FUNCTION [dbo].[SPResponse] (@error INT, @message VARCHAR(max), @result VARCHAR(max))
RETURNS VARCHAR(max)
AS 
BEGIN
    DECLARE @resultResponse AS NVARCHAR(max);

    SET @resultResponse = (
        SELECT 
            error = @error,
            message = @message,
            result = JSON_QUERY(@result)
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER,INCLUDE_NULL_VALUES
    );

    RETURN (@resultResponse);
END;
GO

y la estructura basica de un SP
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [Abas].[SP_Tecnico]
    @data VARCHAR(max),
    @process VARCHAR(max)
    
AS
BEGIN
    DECLARE @idLog AS INT 
    DECLARE @error AS INT = 1
    DECLARE @result AS NVARCHAR(max)
    DECLARE @message AS VARCHAR(150) = 'Error, Por favor vuelva a intentarlo.'

    BEGIN TRY 

        INSERT INTO Log
            (mensaje, contenido, proceso)
        VALUES
            ('SP_Tecnico', @data, @process)
        SET @idLog = SCOPE_IDENTITY();

        
        DECLARE @registros_por_pagina AS INT = 15
        DECLARE @sql AS NVARCHAR(max);
        

        IF (@data = '' OR @data IS NULL)
        BEGIN
            SET @error = 1
            SET @message = 'Error en parámetros enviados'
        END
        ELSE
        BEGIN
            DECLARE @id AS VARCHAR(max) = (SELECT dbo.gPayload(@data, '$.id'))
            DECLARE @pagina AS INT = (SELECT dbo.gPayload(@data, '$.pagina'))

            -- VARIABLES GLOBALES--

           DECLARE @nombre     AS VARCHAR(MAX)          = (SELECT dbo.gPayload(@data, '$.nombre'))
           DECLARE @estado      AS BIT          = (SELECT dbo.gPayload(@data, '$.estado'))
           DECLARE @fechaCreacion       AS DATETIME = (SELECT dbo.gPayload(@data, '$.fechaCreacion'))
           DECLARE @fechaActualizado    AS DATETIME = (SELECT dbo.gPayload(@data, '$.fechaActualizado'))

        END

        DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id
        FROM Abas.CT_Tecnico WITH (NOLOCK)
        WHERE id = @id), NULL);

        -- INSERT OR CREATE--
        IF (@process = 'tecnico.create')
        BEGIN
            IF ((SELECT TOP 1 id FROM Abas.CT_Tecnico WITH (NOLOCK) WHERE nombre = @nombre) IS NULL) 
            BEGIN
                INSERT INTO Abas.CT_Tecnico
                    (nombre,estado,fechaCreacion)
                VALUES
                    (@nombre,@estado,CURRENT_TIMESTAMP)
                SET @error = 0;
                SET @message = 'Registro creado con éxito.';
            END
            ELSE
            BEGIN
                SET @error = 1;
                SET @message = 'El nombre del técnico ya existe.';
            END
        END

        -- EDIT OR READ--
        IF(@process = 'tecnico.edit')
        BEGIN
            IF(@verification IS NULL)
            BEGIN
                SET @error = 2;
                SET @message = 'El registro no existe.';
            END
            ELSE
            BEGIN
                IF ((SELECT TOP 1 id FROM Abas.CT_Tecnico WITH (NOLOCK) WHERE nombre = @nombre AND id <> @id) IS NULL)
                BEGIN
                    UPDATE Abas.CT_Tecnico SET        
                         nombre             = @nombre
                        ,estado             = @estado
                        ,fechaActualizado   = CURRENT_TIMESTAMP
                    WHERE id = @id
                    SET @error = 0;
                    SET @message = 'Registro actualizado con éxito.';
                END
                ELSE
                BEGIN
                    SET @error = 4;
                    SET @message = 'El nombre del técnico ya existe.';
                END
            END
        END

        -- DELETE --
        IF(@process = 'tecnico.delete')
        BEGIN
            IF(@verification IS NULL)
            BEGIN
                SET @error = 2;
                SET @message = 'El registro no existe.';
            END
            ELSE
            BEGIN
                BEGIN TRY
                    DELETE FROM Abas.CT_Tecnico WHERE id = @id
                    SET @error = 0;
                    SET @message = 'Registro eliminado con éxito.';
                END TRY
                BEGIN CATCH
                    SET @error = 5;
                    SET @message = 'El registro no se puede eliminar porque hay información relacionada.';
                    
                END CATCH

            END
        END

        -- GET --
        IF(@process = 'tecnico.get')
        BEGIN
            IF(@verification IS NULL)
            BEGIN
                SET @error = 2;
                SET @message = 'El registro no existe.';
            END
            ELSE
            BEGIN
                SET @result = (SELECT *
                FROM Abas.CT_Tecnico WITH (NOLOCK)
                WHERE id = @id
                FOR JSON PATH, INCLUDE_NULL_VALUES, WITHOUT_ARRAY_WRAPPER)
                SET @error = 0;
                SET @message = '';
            END
        END
       -- LIST --
        IF(@process = 'tecnico.list')
        BEGIN
            SET @sql = 'SELECT * FROM Abas.CT_Tecnico'
            set @error = 0;
            EXECUTE SP_Paginacion @pagina, @sql, @result = @result OUTPUT, @orden = ' fechaCreacion  DESC'
            SET @message = '';
        END

    END TRY
    BEGIN CATCH
        SET @message = ERROR_MESSAGE();

        UPDATE [Log] SET [error] = @message WHERE id = @idLog

        SET @error = 1
        SET @message = 'Ocurrió un error al procesar la acción.'
    END CATCH

    SELECT dbo.SPResponse(@error, @message, @result)

END
GO
 Y DEL CONTROLADOR
 using APIProcedimientos;
using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using System.Threading.Tasks;

namespace API.Controllers.Abastecimiento
{
    public class TecnicoController : BaseAbastecimientoController
    {
        private readonly IServiceData _serviceData;
        public string SPName;
        public string TypeSP;

        public TecnicoController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "dbo.SP_Usuario";
            TypeSP = "SPservices";
        }

        //[Authorize]
        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] TecnicoDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "tecnico.create", "", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }

        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] TecnicoUpdate payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "tecnico.edit", "", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] PaginaSearchDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "tecnico.list", "", HttpContext, TypeSP);
            if (result == null)
            {
                return Unauthorized();
            }
            else
            {
                return Ok(result);
            }
        }
        [HttpDelete]
        public async Task<IActionResult> Delete(int id)
        {
            var itemParse = new ItemId();
            itemParse.id = id;
            
            var result = await _serviceData.SPServices(itemParse, SPName, "tecnico.delete", "", HttpContext, TypeSP);
            if (result == null)
            {
                return Unauthorized();
            }
            else
            {
                return Ok(result);
            }

        }


    }
}

