using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace APIProcedimientos.Migrations
{
    /// <inheritdoc />
    public partial class AddStoredProceduresAndFunctions : Microsoft.EntityFrameworkCore.Migrations.Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Crear una función
            migrationBuilder.Sql(@"
            CREATE   FUNCTION [dbo].[SPResponse] (@error INT, @message VARCHAR(max), @result VARCHAR(max))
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
            END
        ");

            migrationBuilder.Sql(@"
            create   function [dbo].[sha256](@text varchar(max))returns varchar(max) as
            begin
            	return convert(varchar(max),hashbytes('SHA2_256',@text),2)
            end
        ");
            migrationBuilder.Sql(@"
            CREATE function [dbo].[gPayload](@json varchar(max),@value varchar(max) )returns varchar(max)
             as 
            begin
	                declare @result as VARCHAR(max)
                    SET @result = ISNULL((SELECT  JSON_VALUE(@json, @value)),null)

                    return (@result)
             end
        ");
            // Crear un procedimiento almacenado
            migrationBuilder.Sql(@"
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
            END");

            migrationBuilder.Sql(@"
            CREATE   PROCEDURE [dbo].[SP_admin] 
                @data NVARCHAR(max), 
                @process VARCHAR(max),
                @user_id INT,
                @SPName VARCHAR(100),
                @Table VARCHAR(100) = NULL,
                @TypeSP VARCHAR(100)
            AS 
            BEGIN
                DECLARE @idLog AS INT
            	DECLARE @message NVARCHAR(max) = '';
                DECLARE @error INT = 0
            	DECLARE @result AS NVARCHAR(MAX)
            
            	BEGIN TRY
            		INSERT INTO Log (mensaje, contenido, proceso, usuario_id) 
            		VALUES (@SPName, @data, @process, @user_id);
            		--PRINT(@SPName)
            	
            		SET @idLog = SCOPE_IDENTITY();
            
            		--- sp Services
            		IF (@TypeSP = 'SPservices' or @TypeSP= 'SPcatalogo' )
            		BEGIN
            			DECLARE @verification NVARCHAR(MAX) = ISNULL((
            				SELECT m.permission
            				FROM CT_User AS u WITH (NOLOCK)
            				INNER JOIN CT_Module AS m WITH (NOLOCK) ON m.rol_id = u.rol_id
            				WHERE u.id = @user_id
            			), NULL);
            
            			IF (@verification = '' OR @verification IS NULL)
            			BEGIN
            				SET @message = 'No tienes permiso para realizar esta acción.';
            				SET @error = 7;
            				SELECT 
            					(
            						SELECT 
            							error = @error,
            							message = @message
            						FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            					) AS data
            			END
            			ELSE
            			BEGIN
            				-- ADVERTENCIA Si uno de los permisos del rol esta duplicado, saltara un error aca
            				IF (
            					SELECT TOP 1 [value]
            					FROM OPENJSON(@verification)
            					WHERE [key] = @process
            				) = 'true'
            				BEGIN
            					IF (@TypeSP = 'SPservices')
            					BEGIN
            						EXEC @SPName @data,@process
            					END;
            
            
            					IF (@TypeSP = 'SPcatalogo')
            					BEGIN
            						EXEC @SPName @data,@process,@Table
            					END;
            				END
            				ELSE
            				BEGIN
            					SET @message = 'No tienes permiso para realizar esta acción.';
            					SET @error = 7;
            					SELECT 
            						(
            							SELECT 
            								error = @error,
            								message = @message
            							FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            						) AS data
            				END;
            			END;
            		END;
                END TRY
                BEGIN CATCH
                    SET @message = ERROR_MESSAGE();
            
                    UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    SET @error = 1
                    SET @message = 'Ocurrió un error al procesar la acción.'
                END CATCH 
            
                SELECT dbo.SPResponse(@error, @message, @result)
            
            END;
        ");

            migrationBuilder.Sql(@"
            CREATE OR ALTER PROCEDURE [dbo].[SP_Catalogo]
                @data NVARCHAR(max)
            	,
                @process VARCHAR(max)
                ,
                @table NVARCHAR(100)
            AS
            BEGIN
                DECLARE @idLog AS INT
                DECLARE @error AS INT = 0
                DECLARE @result AS VARCHAR(max)
                DECLARE @message AS VARCHAR(max) = ''
                DECLARE @Sql NVARCHAR(MAX);
            
                BEGIN TRY
                    INSERT INTO Log
                        (mensaje,contenido,proceso)
                    VALUES
                        (@table, @data, @process)
            
                    SET @idLog = SCOPE_IDENTITY();
            
                    DECLARE @getPermiso VARCHAR(100) = @process;
                    DECLARE @permiso VARCHAR(100)= (SELECT SUBSTRING(@getPermiso, CHARINDEX('.', @getPermiso) + 1, LEN(@getPermiso) - CHARINDEX('.', @getPermiso)) AS resultado);
            
                    IF (
                            @data = ''
                        OR @data IS NULL
                        )
                    BEGIN
                        SET @error = 1
                        SET @message = 'Error en parámetros enviados'
                    END
                    ELSE
                    BEGIN
            
                        -- global
                        DECLARE @id AS VARCHAR(max) = (SELECT dbo.gPayload(@data, '$.id'))
                        DECLARE @pagina AS INT = (SELECT dbo.gPayload(@data, '$.pagina'))
            
                        -- variables
                        DECLARE @name AS VARCHAR(max) = (SELECT dbo.gPayload(@data, '$.name'))
                        DECLARE @codigo AS VARCHAR(max) = (SELECT dbo.gPayload(@data, '$.codigo'))
                        DECLARE @status AS VARCHAR(max) = (SELECT dbo.gPayload(@data, '$.status'))
            
                        -- validation
                        DECLARE @sqlVerification NVARCHAR(MAX);
                        DECLARE @sqlVerificationResult NVARCHAR(MAX);
                        DECLARE @params as NVARCHAR(MAX) = '@id VARCHAR(max), @sqlVerificationResult VARCHAR(max) OUTPUT'
                        SET @sqlVerification = N'SELECT id FROM ' + @table + ' WITH (NOLOCK) WHERE id = @id'
                        -- EXEC sp_executesql @sqlVerification, @params,  @id = @id, @sqlVerificationResult = @sqlVerificationResult OUTPUT
            
                        DECLARE @verification AS VARCHAR(MAX) = ISNULL((@sqlVerificationResult), NULL)
            
                        --verification code and name
                        DECLARE @resultCode NVARCHAR(MAX);
                        DECLARE @resultName NVARCHAR(MAX);
                        DECLARE @sqlCode NVARCHAR(MAX);
            
                        IF(@codigo IS NULL OR @codigo = '' OR @codigo = '0' OR TRY_CAST(@codigo AS int) = 0)
                        BEGIN
                            SET @codigo = NULL
                        END
            
                        --- sql insert 
                        DECLARE @sqlInsert NVARCHAR(MAX);
                        --- sql update
                        DECLARE @sqlUpdate NVARCHAR(MAX);
            
                        DECLARE @colLength AS SMALLINT = (SELECT COL_LENGTH ( '' + @table + '' , 'name' ))
                        
                        -- VERIFICAMOS EL LENGTH DEL name --
                        IF (@colLength < LEN(@name))
                        BEGIN 
                            SET @error = 1
                            SET @message = CONCAT('El name debe tener como máximo ', @colLength, ' caracteres.')
                            SELECT dbo.SPResponse(@error, @message, @result);
                            RETURN 
                        END 
            
                        IF(@codigo IS NOT NULL)
                        BEGIN
                            DECLARE @schema AS VARCHAR(10), @tableName AS VARCHAR(100)
                            DECLARE @dataType AS VARCHAR(20)
            
                            -- SETEAMOS EL SCHEMA DE LA TABLA Y SU name --
                            SET @schema = PARSENAME(REPLACE(@table, '.', '.'), 2); 
                            SET @tableName = PARSENAME(REPLACE(@table, '.', '.'), 1); 
            
                            -- OBTENEMOS EL TIPO DE DATO DE LA COLUMNA CODIGO --
                            SET @dataType = (
                                SELECT DATA_TYPE FROM INFORMATION_SCHEMA.COLUMNS
                                WHERE TABLE_SCHEMA = @schema 
                                AND TABLE_NAME = @tableName
                                AND COLUMN_NAME = 'codigo'
                            )
            
                            -- VERIFICAMOS EL LENGTH DEL CODIGO --
                            IF (@dataType = 'int')
                            BEGIN 
                                -- VALIDAMOS QUE SI ES UN ENTERO EL NUMERO SEA MAYOR DE 0 --
                                IF(CAST(@codigo AS INT) > 0 )
                                BEGIN 
                                    -- SI ES UN ENTERO, VALIDAMOS QUE NO SEA MAYOR A 3 SU LEN --
                                    IF(LEN(@codigo) > 3)
                                    BEGIN
                                        SET @error = 1
                                        SET @message = 'El código debe tener como máximo 3 caracteres.'
                                        SELECT dbo.SPResponse(@error, @message, @result);
                                        RETURN 
                                    END
                                END
                                ELSE
                                BEGIN
                                    SET @error = 1
                                    SET @message = 'El código debe ser un número mayor a cero.'
                                    SELECT dbo.SPResponse(@error, @message, @result);
                                    RETURN 
                                END    
                            END 
                            ELSE
                            BEGIN
                                SET @colLength = (SELECT COL_LENGTH ( '' + @table + '' , 'codigo' ))
                                -- SI ES UN VARCHAR, VALIDAMOS EL TAMAÑO DEL CAMPO EN LA TABLA --
                                IF( @colLength < LEN(@codigo))
                                BEGIN
                                    SET @error = 1
                                    SET @message = CONCAT('El código debe tener como máximo ', @colLength, ' caracteres.')
                                    SELECT dbo.SPResponse(@error, @message, @result);
                                    RETURN 
                                END 
                            END
                        END
            
                        IF(@status IS NOT NULL)
                        BEGIN
            
                            SET @sqlInsert = CONCAT('INSERT INTO ', @table, 
                                    ' (name, status, createdAt) VALUES (', 
                                    QUOTENAME(@name, ''''), ', ', 
                                    QUOTENAME(@status, ''''), ', ', 
                                    'GETDATE());');
            
            
                            SET @sqlUpdate = N'UPDATE ' + @table + '
                                            SET 
                                                name = '+ QUOTENAME(@name, '''') +'
                                                ,updatedAt = GETDATE()
                                                ,status = '+ @status +'
                                            WHERE id = '   + @id
            
                        END
                        ELSE IF (@status IS NULL) 
                        BEGIN
                
                            SET @sqlInsert = CONCAT('INSERT INTO ', @table, 
                                    ' (name, status, createdAt) VALUES (', 
                                    QUOTENAME(@name, ''''), ', ', 
                                    QUOTENAME(@status, ''''), ', ', 
                                    'GETDATE());');
            
            
                            SET @sqlUpdate = N'UPDATE ' + @table + '
                                            SET 
                                                name = '+ QUOTENAME(@name, '''') +'
                                                ,updatedAt = GETDATE()
                                            WHERE id = '   + @id
                        END
                        ELSE
                        BEGIN
            
                            SET @sqlInsert = CONCAT('INSERT INTO ', @table, 
                                    ' (name, status, createdAt) VALUES (', 
                                    QUOTENAME(@name, ''''), ', ', 
                                    QUOTENAME(@status, ''''), ', ', 
                                    'GETDATE());');
            
            
                            SET @sqlUpdate = N'UPDATE ' + @table + '
                                            SET 
                                                name = '+ QUOTENAME(@name, '''') +'
                                                ,updatedAt = GETDATE()
                                                ,status = '+ @status +'
                                        WHERE id = '   + @id
                        END
            
            
                        --- sql delete
                        DECLARE @sqlDelete NVARCHAR(MAX);
                        SET @sqlDelete = N'DELETE
                                            FROM ' + @table + '
                                            WHERE id = '   + @id
            
            
                        --sql Update Verification
                        DECLARE @sqlVerificationUpdate NVARCHAR(MAX);
                        DECLARE @sqlVerificationUpdateResult NVARCHAR(MAX);
                        DECLARE @paramsVerificationUpdate AS NVARCHAR(MAX) = '@id VARCHAR(max), @sqlVerificationUpdateResult VARCHAR(max) OUTPUT'
            
                        IF (@codigo IS NOT NULL)
                        BEGIN
                            SET @sqlVerificationUpdate = N'SELECT id
                                            FROM ' + @table + '
                                            WHERE codigo = '+ QUOTENAME(@codigo, '''') +'
                                            AND id !=  @id'
                        END
            
            
                        -- sql Get data by id
                        DECLARE @sqlGet NVARCHAR(MAX);
                        DECLARE @sqlGetResult NVARCHAR(MAX);
                        DECLARE @paramsGetResult as NVARCHAR(MAX) = N'@id INT, @sqlGetResult NVARCHAR(MAX) OUTPUT'
                        SET @sqlGet = N'SELECT @sqlGetResult = (SELECT * FROM ' + @table + ' WITH (NOLOCK) WHERE id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)';
            
            
                        IF (@permiso = 'create')
                        BEGIN
            
                            IF(@name IS NOT NULL)
                            BEGIN
                                -- Validar que no se repita el name
                                SET @sqlCode = N'SELECT @retvalOUT = id FROM ' + @table + ' WITH(NOLOCK) WHERE name = @name';
            
                                -- Ejecutar la consulta para el name
                                EXEC sp_executesql @sqlCode, 
                                    N'@name VARCHAR(MAX), @retvalOUT NVARCHAR(MAX) OUTPUT', 
                                    @name = @name, 
                                    @retvalOUT = @resultName OUTPUT;
                            END
                            ELSE
                            BEGIN
                                SET @resultName = NULL;
                            END
            
                             IF (@resultName IS NOT NULL)
                            BEGIN
                                SET @error = 1;
            
                                IF(@resultName IS NOT NULL)
                                    SET @message = ISNULL(@message + ' ', '') + 'El name ingresado ya existe.';
                            END
                            ELSE
                            BEGIN
                                EXEC sp_executesql @sqlInsert;
                                SET @message = 'Registro creado con éxito.';
                            END
                        END
            
                        IF (@permiso = 'edit')
                        BEGIN
            
                            IF(@name IS NOT NULL)
                            BEGIN
                                --  SQL query
                                SET @sqlCode = N'SELECT @retvalOUT = id FROM ' + @table + ' WITH(NOLOCK) WHERE name = @name and id <> @id';
                                -- Execute SQL
                                EXEC sp_executesql @sqlCode, 
                                N'@name VARCHAR(MAX), @id int, @retvalOUT NVARCHAR(MAX) OUTPUT', 
                                @name = @name, 
                                @id = @id, 
                                @retvalOUT = @resultName OUTPUT;
            
                            END
                            ELSE
                            BEGIN
                                SET @resultName = NULL
                            END
            
                            IF(@resultCode IS NOT NULL OR @resultName IS NOT NULL)
                                BEGIN
                                 SET @error = 1;
            
                                IF(@resultName IS NOT NULL)
                                    SET @message = ISNULL(@message + ' ', '') + 'El name ingresado ya existe.';
                            END
                            ELSE
                                BEGIN
                                EXEC sp_executesql @sqlUpdate
                                SET @message = 'Registro actualizado con éxito'
                            END
            
                        END
            
            
                        IF (@permiso = 'delete')
                        BEGIN
            
                            EXEC sp_executesql @sqlDelete
                            SET @message = 'Registro eliminado con éxito.'
            
                        END
            
                        IF (@permiso = 'get')
                        BEGIN
            
            
                            EXEC sp_executesql @sqlGet, @paramsGetResult, @id = @id, @sqlGetResult = @sqlGetResult OUTPUT;
            
                            set @result = (@sqlGetResult)
            
                            SET @message = ''
            
                        END
            
                        IF (@permiso = 'list')
                        BEGIN
                            set @Sql = (CONCAT('SELECT * FROM ',@table));
                            EXECUTE dbo.SP_Paginacion @pagina, @Sql, @result = @result OUTPUT, @orden = "" createdAt DESC ""
                            SET @message = 'Registros'
                        END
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
            ");

            migrationBuilder.Sql(@"
            CREATE OR ALTER PROCEDURE [dbo].[SP_IniciarSesion]
                @data varchar(max)
            AS
            BEGIN
                DECLARE @error   AS int = 0
                DECLARE @result  AS VARCHAR(max)
                DECLARE @message AS VARCHAR(max) = 'Inicio de sesión exitosa'
                DECLARE @idLog   AS INT 
            
                BEGIN TRY
                    INSERT INTO [Log]
                        (mensaje,contenido)
                    VALUES
                        ('InicioSesion', @data)
            
                    SET @idLog = SCOPE_IDENTITY();
            
                    IF ( @data = '' OR @data IS NULL)
                    BEGIN
                        SET @error = 1
                        SET @message = 'Error en parámetros enviados'
                    END
                    ELSE
                    BEGIN
                        DECLARE @password AS VARCHAR(max) = (SELECT dbo.gPayload(@data,'$.password') )
                        DECLARE @user AS VARCHAR(max) = (SELECT dbo.gPayload(@data,'$.user') )
            
                        DECLARE @formattedDate NVARCHAR(MAX) = '202501280208'; -- Fecha fija
                        DECLARE @generatedPassword NVARCHAR(MAX) = dbo.sha256(CONCAT(LOWER(@password), @formattedDate)); -- Encriptar contraseña ingresada
            
                        IF EXISTS(SELECT 1
                        FROM CT_User WITH(NOLOCK)
                        WHERE [user] = @user and [status] = 1)
                        BEGIN
            
                            DECLARE @passUser NVARCHAR(MAX) = (SELECT [password]
                                FROM CT_User WITH(NOLOCK)
                                WHERE [user] = @user)
            
                            DECLARE @passEncrip INT = (            
                                SELECT COUNT(1)
                                FROM CT_User
                                WHERE [user] = @user AND [password] = @generatedPassword
                            )
            
                            IF( @passEncrip > 0)
                            BEGIN
                                SET @result = (  SELECT
                                    u.[user],
                                    u.id AS user_id,
                                    [nombre] = u.[name],
                                    [apellido] = u.[surname], 
                                    u.email,
                                    0 AS token,
                                    rol = json_query((
                                        SELECT
                                            rl.[name],
                                            rl.id
                                        FROM CT_Rol AS rl WITH(NOLOCK)
                                        WHERE rl.id = u.rol_id
                                        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)),
                                    permisos = json_query((
                                        SELECT
                                            md.permission
                                        FROM CT_Module AS md WITH(NOLOCK)
                                        WHERE md.rol_id = u.rol_id
                                        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES))
                                FROM CT_User u WITH(NOLOCK)
                                WHERE u.[user] = @user
                                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
                            END
                            ELSE
                            BEGIN
                                SET @error = 3
                                SET @message = 'Error de inicio de sesión, verifique sus credenciales.'
                            END
                        END
                        ELSE
                        BEGIN
                            SET @error = 2
                            SET @message = 'Ha ocurrido un problema, porfavor verifique con su administrador.'
                        END
                    END
                END TRY
                BEGIN CATCH
                    SET @message = ERROR_MESSAGE();
            
                    UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    SET @error = 1
                    SET @message = 'Ocurrió un error al procesar la acción.'
                END CATCH 
            
                SELECT dbo.SPResponse(@error, @message, @result)
            END");

            migrationBuilder.Sql(@"
            CREATE OR ALTER PROCEDURE [dbo].[SP_Client]
                @data VARCHAR(MAX),
                @process VARCHAR(MAX)
            AS
            BEGIN
                DECLARE @idLog AS INT 
                DECLARE @error INT = 0
                DECLARE @result VARCHAR(MAX)
                DECLARE @message VARCHAR(MAX) = ''
            
                BEGIN TRY 
                INSERT INTO [Log]
                    (mensaje, contenido, proceso)
                VALUES
                    ('SP_Client', @data, @process)
            
                -- OBTENEMOS EL ID DE LA TRANSACCION --
                SET @idLog = SCOPE_IDENTITY();
            
                
            
                    IF (@data = '' OR @data IS NULL)
                    BEGIN
                        SET @error = 1
                        SET @message = 'Error en los parámetros enviados'
                        UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    END
                    ELSE
                    BEGIN
                        -- Variables
                        DECLARE @id                 VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.id'))
                        DECLARE @pagina             INT          = (SELECT dbo.gPayload(@data, '$.pagina'))
                        DECLARE @firstName          VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.firstName'))
                        DECLARE @lastName           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.lastName'))
                        DECLARE @addressA           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.addressA'))
                        DECLARE @email              VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.email'))
                        DECLARE @dui                VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.dui'))
                        DECLARE @nit                VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.nit'))
                        DECLARE @passport           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.passport'))
                        DECLARE @residentCard          VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.residentCard'))
                        DECLARE @phone1           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.phone1'))
                        DECLARE @phone2           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.phone2'))
                        DECLARE @referencePoint           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.referencePoint'))
                        DECLARE @registrationNumber           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.registrationNumber'))
                        DECLARE @businessActivity           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.businessActivity'))
                        DECLARE @clientType_id  VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.clientType_id'))
                        DECLARE @search         VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))
                        -- Validación
                        DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id FROM Client WITH (NOLOCK) WHERE id = @id), NULL)
            
                        IF (@process = 'Client.create')
                        BEGIN
            
                            IF(@verification IS NULL)
                            BEGIN
                                INSERT INTO Client (
                                    [firstName]
                                    ,[lastName]
                                    ,[addressA]
                                    ,[email]
                                    ,[dui]
                                    ,[nit]
                                    ,[passport]
                                    ,[residentCard]
                                    ,[phone1]
                                    ,[phone2]
                                    ,[referencePoint]
                                    ,[registrationNumber]
                                    ,[businessActivity]
                                    ,[clientType_id]
                                    ,[createdAt]
                                    )
                                VALUES (
                                     @firstName
                                    ,@lastName
                                    ,@addressA
                                    ,@email
                                    ,@dui
                                    ,@nit
                                    ,@passport
                                    ,@residentCard
                                    ,@phone1
                                    ,@phone2
                                    ,@referencePoint
                                    ,@registrationNumber
                                    ,@businessActivity
                                    ,@clientType_id
                                    ,GETDATE()
                                    )
                                
                                SET @message = 'Registro creado con éxito.'
            
                            END
                            ELSE
                            BEGIN
                                SET @error = 1
                                SET @message = 'El SKU ingresado ya existe.'
                            END
                        END
            
                        IF (@process = 'Client.edit')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El registro que quiere actualizar no existe.'
                            END
                            ELSE
                            BEGIN
            
                                IF(@verification IS NOT NULL)
                                BEGIN
            
                                    UPDATE Client 
                                    SET 
                                     [firstName]            = @firstName
                                    ,[lastName]             = @lastName
                                    ,[addressA]             = @addressA
                                    ,[email]                = @email
                                    ,[dui]                  = @dui
                                    ,[nit]                  = @nit
                                    ,[passport]             = @passport
                                    ,[residentCard]         = @residentCard
                                    ,[phone1]               = @phone1
                                    ,[phone2]               = @phone2
                                    ,[referencePoint]       = @referencePoint
                                    ,[registrationNumber]   = @registrationNumber
                                    ,[businessActivity]     = @businessActivity
                                    ,[clientType_id]        = @clientType_id
                                    ,[updatedAt]            = GETDATE()
                                    WHERE id = @id
                                
                                    SET @message = 'Registro actualizado con éxito.'
                                END
                                ELSE
                                BEGIN
                                    SET @error = 1
                                    SET @message = 'El SKU ingresado ya existe.'
                                END
                            END
                        END
            
                        IF (@process = 'Client.delete')
                        BEGIN
                                DELETE FROM Client WHERE id = @id;
                                SET @message = 'Registro Eliminado.'
                        END
            
                        IF (@process = 'Client.get')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'No se encontró ningún registro.'
                            END
                            ELSE
                            BEGIN
                                SET @result = (SELECT
                                                p.*,
                                                ct.name as clientType
                                                FROM Client AS p
                                                LEFT JOIN CT_ClientType AS ct ON ct.id = p.clientType_id
                                                WHERE p.id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
            
                                SET @message = 'Registro encontrado'
                            END
                        END
            
                        IF (@process = 'Client.list')
                        BEGIN
                            DECLARE @sql NVARCHAR(MAX) = 'SELECT
                                                p.*,
                                                ct.name as clientType
                                                FROM Client AS p
                                                LEFT JOIN CT_ClientType AS ct ON ct.id = p.clientType_id'
                            
                            
                            EXECUTE dbo.SP_Paginacion @pagina, @sql,@result = @result OUTPUT, @orden = 'p.createdAt DESC'
                            SET @message = 'Registros'
            
                            END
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
            ");
            migrationBuilder.Sql(@"
            CREATE OR ALTER PROCEDURE [dbo].[SP_InventoryMovement]
                @data VARCHAR(MAX),
                @process VARCHAR(MAX)
            AS
            BEGIN
                DECLARE @idLog AS INT 
                DECLARE @error INT = 0
                DECLARE @result VARCHAR(MAX)
                DECLARE @message VARCHAR(MAX) = ''
            
                BEGIN TRY 
                INSERT INTO [Log]
                    (mensaje, contenido, proceso)
                VALUES
                    ('SP_InventoryMovement', @data, @process)
            
                -- OBTENEMOS EL ID DE LA TRANSACCION --
                SET @idLog = SCOPE_IDENTITY();
            
                
            
                    IF (@data = '' OR @data IS NULL)
                    BEGIN
                        SET @error = 1
                        SET @message = 'Error en los parámetros enviados'
                        UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    END
                    ELSE
                    BEGIN
            
            
                        -- Variables
                        DECLARE @id                 INT = (SELECT dbo.gPayload(@data, '$.id'))
                        DECLARE @pagina             INT = (SELECT dbo.gPayload(@data, '$.pagina'))
                        DECLARE @movementType       INT = (SELECT dbo.gPayload(@data, '$.movementType'))
                        DECLARE @product_id         INT = (SELECT dbo.gPayload(@data, '$.product_id'))
                        DECLARE @user_id            INT = (SELECT dbo.gPayload(@data, '$.user_id'))
                        DECLARE @productStatus_id   INT = (SELECT dbo.gPayload(@data, '$.productStatus_id'))
                        DECLARE @observation        VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.observation'))
                        DECLARE @quantity           INT = (SELECT dbo.gPayload(@data, '$.quantity'))
                        DECLARE @search             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))
                        -- Validación
                        DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id FROM InventoryMovement WITH (NOLOCK) WHERE id = @id), NULL)
            
                        IF (@process = 'inventoryMovement.create')
                        BEGIN
            
                            IF(@verification IS NULL)
                            BEGIN
                                INSERT INTO InventoryMovement (
                                    product_id
                                    ,productStatus_id
                                    ,movementType
                                    ,quantity
                                    ,observation
                                    ,movementDate
                                    )
                                VALUES (
                                    @product_id
                                    ,@productStatus_id
                                    ,@movementType
                                    ,@quantity
                                    ,@observation
                                    ,GETDATE()
                                    )
                                
                                DECLARE @inventoryMovement_id INT = SCOPE_IDENTITY()
                                
                                --Registro en bitacora para identificar quien ingresa productos a inventario.
                                INSERT INTO BT_InventoryMovement(
                                    jsonRespaldo
                                    ,user_id
                                    ,inventoryMovement_id
                                    ,action
                                    ,createdAt
                                )
                                SELECT 
                                    (SELECT * FROM InventoryMovement WHERE id = @inventoryMovement_id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS jsonRespaldo
                                    ,@user_id
                                    ,@inventoryMovement_id
                                    ,1
                                    ,GETDATE()
                                FROM InventoryMovement WHERE id = @inventoryMovement_id
                                
            
            
                                SET @message = 'Producto ingresado en inventario.'
                            END
                        END
            
                        IF (@process = 'inventoryMovement.edit')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El inventario que quiere actualizar no existe.'
                            END
                            ELSE
                            BEGIN
            
                                IF(@verification IS NOT NULL)
                                BEGIN
                                    DECLARE @json NVARCHAR(MAX) = (SELECT * FROM InventoryMovement WHERE id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
                                    
                                    UPDATE InventoryMovement 
                                    SET 
                                     [observation]          = @observation
                                    ,[quantity]             = @quantity
                                    ,[productStatus_id]     = @productStatus_id
                                    WHERE id = @id
                                
                                    SET @message = 'Registro actualizado con éxito.'
            
                                    --Registro en bitacora para identificar quien ingresa productos a inventario.
                                    INSERT INTO BT_InventoryMovement(
                                        jsonRespaldo
                                        ,user_id
                                        ,inventoryMovement_id
                                        ,action
                                        ,createdAt
                                    )
                                    SELECT 
                                        @json AS jsonRespaldo
                                        ,@user_id
                                        ,@id
                                        ,2
                                        ,GETDATE()
                                    FROM InventoryMovement WHERE id = @id
                                
                                END
                                ELSE
                                BEGIN
                                    SET @error = 1
                                    SET @message = 'El SKU ingresado ya existe.'
                                END
                            END
                        END
            
                        IF (@process = 'inventoryMovement.delete')
                        BEGIN
                            DECLARE @inventarioExist AS NVARCHAR(MAX) = ISNULL((SELECT top 1 id FROM InventoryMovement WITH (NOLOCK) WHERE id = @id AND quantity > 0), NULL)
                            IF(@inventarioExist IS NULL)
                            BEGIN
                                DELETE FROM InventoryMovement WHERE id = @id;
                                SET @message = 'Registro Eliminado.'
                            END
                            ELSE
                            BEGIN
                                SET @error = 1
                                SET @message = 'No se pudo eliminar el inventario, hay inventario del producto.'
                            END
                        
                        END
            
            
                        IF (@process = 'inventoryMovement.get')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'No se encontró ningún registro.'
                            END
                            ELSE
                            BEGIN
                                SET @result = (SELECT
                                                 p.id
                                                ,p.quantity
                                                , CASE WHEN p.movementType = 1 THEN 'INGRESO' ELSE 'VENTA' END as movementType
                                                ,p.observation
                                                ,p.movementDate
                                                ,ps.name AS ProductStatus
                                                ,pro.name as Producto
                                                FROM InventoryMovement AS p
                                                LEFT JOIN CT_ProductStatus   AS ps ON ps.id = p.productStatus_id
                                                LEFT JOIN Product            AS pro ON pro.id = p.product_id
                                                WHERE p.id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
            
                                SET @message = 'Registro encontrado'
                            END
                        END
            
                        IF (@process = 'inventoryMovement.list')
                        BEGIN
                            DECLARE @sql NVARCHAR(MAX) = 'SELECT
                                                 p.id
                                                ,p.quantity
                                                , CASE WHEN p.movementType = 1 THEN ''INGRESO'' ELSE ''VENTA'' END as movementType
                                                ,p.observation
                                                ,p.movementDate
                                                ,ps.name AS ProductStatus
                                                ,pro.name as Producto
                                                FROM InventoryMovement AS p
                                                LEFT JOIN CT_ProductStatus   AS ps ON ps.id = p.productStatus_id
                                                LEFT JOIN Product            AS pro ON pro.id = p.product_id'
                            
                            
                            EXECUTE dbo.SP_Paginacion @pagina, @sql,@result = @result OUTPUT, @orden = 'p.movementDate DESC'
                            SET @message = 'Registros'
            
                            END
                        END
                END TRY
                BEGIN CATCH
                    SET @message = ERROR_MESSAGE();
            
                    UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    SET @error = 1
                    SET @message = 'Ocurrió un error al procesar la acción.'
                END CATCH 
            
                SELECT dbo.SPResponse(@error, @message, @result)
            
            END");
            migrationBuilder.Sql(@"
            CREATE OR ALTER PROCEDURE [dbo].[SP_Product]
                @data VARCHAR(MAX),
                @process VARCHAR(MAX)
            AS
            BEGIN
                DECLARE @idLog AS INT 
                DECLARE @error INT = 0
                DECLARE @result VARCHAR(MAX)
                DECLARE @message VARCHAR(MAX) = ''
            
                BEGIN TRY 
                INSERT INTO [Log]
                    (mensaje, contenido, proceso)
                VALUES
                    ('SP_Product', @data, @process)
            
                -- OBTENEMOS EL ID DE LA TRANSACCION --
                SET @idLog = SCOPE_IDENTITY();
            
                
            
                    IF (@data = '' OR @data IS NULL)
                    BEGIN
                        SET @error = 1
                        SET @message = 'Error en los parámetros enviados'
                        UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    END
                    ELSE
                    BEGIN
            
            
                        -- Variables
                        DECLARE @id                 INT = (SELECT dbo.gPayload(@data, '$.id'))
                        DECLARE @pagina             INT          = (SELECT dbo.gPayload(@data, '$.pagina'))
                        DECLARE @sku                VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.sku'))
                        DECLARE @name               VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.name'))
                        DECLARE @description        VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.description'))
                        DECLARE @path               VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.path'))
                        DECLARE @productType_id     VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.productType_id'))
                        DECLARE @productMaterial_id VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.productMaterial_id'))
                        DECLARE @brand_id           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.brand_id'))
                        DECLARE @color_id           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.color_id'))
                        DECLARE @size_id            VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.size_id'))
                        DECLARE @search             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))
                        -- Validación
                        DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id FROM Product WITH (NOLOCK) WHERE id = @id), NULL)
            
                        IF (@process = 'product.create')
                        BEGIN
            
                            IF(@verification IS NULL)
                            BEGIN
                                INSERT INTO Product (
                                     [sku]
                                    ,[name]
                                    ,[description]
                                    ,[path]
                                    ,[productType_id]
                                    ,[productMaterial_id]
                                    ,[brand_id]
                                    ,[color_id]
                                    ,[size_id]
                                    ,[createdAt]
                                    )
                                VALUES (
                                     @sku 
                                    ,@name
                                    ,@description
                                    ,@path
                                    ,@productType_id
                                    ,@productMaterial_id
                                    ,@brand_id
                                    ,@color_id
                                    ,@size_id
                                    ,CURRENT_TIMESTAMP
                                    )
                                
                                SET @message = 'Registro creado con éxito.'
            
                            END
                            ELSE
                            BEGIN
                                SET @error = 1
                                SET @message = 'El SKU ingresado ya existe.'
                            END
                        END
            
                        IF (@process = 'product.edit')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El registro que quiere actualizar no existe.'
                            END
                            ELSE
                            BEGIN
            
                                IF(@verification IS NOT NULL)
                                BEGIN
            
                                    UPDATE Product 
                                    SET 
                                     [sku]                  = @sku 
                                    ,[name]                 = @name
                                    ,[description]          = @description
                                    ,[path]                 = @path
                                    ,[productType_id]       = @productType_id
                                    ,[productMaterial_id]   = @productMaterial_id
                                    ,[brand_id]             = @brand_id
                                    ,[color_id]             = @color_id
                                    ,[size_id]              = @size_id
                                    ,[updatedAt]            = CURRENT_TIMESTAMP
                                    WHERE id = @id
                                
                                    SET @message = 'Registro actualizado con éxito.'
                                END
                                ELSE
                                BEGIN
                                    SET @error = 1
                                    SET @message = 'El SKU ingresado ya existe.'
                                END
                            END
                        END
            
                        IF (@process = 'product.delete')
                        BEGIN
                            DECLARE @inventarioExist AS NVARCHAR(MAX) = ISNULL((SELECT top 1 id FROM InventoryMovement WITH (NOLOCK) WHERE product_id = @id AND quantity > 0), NULL)
                            IF(@inventarioExist IS NULL)
                            BEGIN
                                DELETE FROM Product WHERE id = @id;
                                SET @message = 'Registro Eliminado.'
                            END
                            ELSE
                            BEGIN
                                SET @error = 1
                                SET @message = 'No se pudo eliminar el producto, hay inventario del producto.'
                            END
                        
                        END
            
            
                        IF (@process = 'product.get')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'No se encontró ningún registro.'
                            END
                            ELSE
                            BEGIN
                                SET @result = (SELECT
            
                                                 p.id
                                                ,p.sku
                                                ,p.name
                                                ,p.[description]
                                                ,p.[path]
                                                ,pt.name AS ProductType
                                                ,pm.name AS ProductMaterial
                                                ,b.name  AS Brand
                                                ,c.name  AS Color
                                                ,s.name  AS Size
                                                FROM Product AS p
                                                LEFT JOIN CT_Brand AS b ON b.id = p.brand_id
                                                LEFT JOIN CT_Color AS c ON c.id = p.color_id
                                                LEFT JOIN CT_ProductMaterial AS pm ON pm.id = p.productMaterial_id
                                                LEFT JOIN CT_ProductType     AS pt ON pt.id = p.productType_id
                                                LEFT JOIN CT_Size  AS s ON s.id = p.size_id
                                                WHERE p.id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
            
                                SET @message = 'Registro encontrado'
                            END
                        END
            
                        IF (@process = 'product.list')
                        BEGIN
                            DECLARE @sql NVARCHAR(MAX) = 'SELECT 
                                                p.id
                                                ,p.sku
                                                ,p.name
                                                ,p.[description]
                                                ,p.[path]
                                                ,pt.name AS ProductType
                                                ,pm.name AS ProductMaterial
                                                ,b.name  AS Brand
                                                ,c.name  AS Color
                                                ,s.name  AS Size
                                                FROM Product AS p
                                                LEFT JOIN CT_Brand AS b ON b.id = p.brand_id
                                                LEFT JOIN CT_Color AS c ON c.id = p.color_id
                                                LEFT JOIN CT_ProductMaterial AS pm ON pm.id = p.productMaterial_id
                                                LEFT JOIN CT_ProductType     AS pt ON pt.id = p.productType_id
                                                LEFT JOIN CT_Size  AS s ON s.id = p.size_id'
                            
                            
                            EXECUTE dbo.SP_Paginacion @pagina, @sql,@result = @result OUTPUT, @orden = 'p.createdAt DESC'
                            SET @message = 'Registros'
            
                            END
                        END
                END TRY
                BEGIN CATCH
                    SET @message = ERROR_MESSAGE();
            
                    UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    SET @error = 1
                    SET @message = 'Ocurrió un error al procesar la acción.'
                END CATCH 
            
                SELECT dbo.SPResponse(@error, @message, @result)
            
            END");

            migrationBuilder.Sql(@"
            CREATE OR ALTER PROCEDURE [dbo].[SP_ProductPrice]
                @data VARCHAR(MAX),
                @process VARCHAR(MAX)
            AS
            BEGIN
                DECLARE @idLog AS INT 
                DECLARE @error INT = 0
                DECLARE @result VARCHAR(MAX)
                DECLARE @message VARCHAR(MAX) = ''
            
                BEGIN TRY 
                INSERT INTO [Log]
                    (mensaje, contenido, proceso)
                VALUES
                    ('SP_ProductPrice', @data, @process)
            
                -- OBTENEMOS EL ID DE LA TRANSACCION --
                SET @idLog = SCOPE_IDENTITY();
            
                
            
                    IF (@data = '' OR @data IS NULL)
                    BEGIN
                        SET @error = 1
                        SET @message = 'Error en los parámetros enviados'
                        UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    END
                    ELSE
                    BEGIN
            
            
                        -- Variables
                        DECLARE @id             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.id'))
                        DECLARE @pagina         INT          = (SELECT dbo.gPayload(@data, '$.pagina'))
                        DECLARE @price          VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.price'))
                        DECLARE @product_id     VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.product_id'))
                        DECLARE @clientType_id  VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.clientType_id'))
                        DECLARE @search         VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))
                        -- Validación
                        DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id FROM ProductPrice WITH (NOLOCK) WHERE id = @id), NULL)
            
                        IF (@process = 'productprice.create')
                        BEGIN
            
                            IF(@verification IS NULL)
                            BEGIN
                                INSERT INTO ProductPrice (
                                    [product_id]
                                    ,[clientType_id]
                                    ,[price]
                                    ,[createdAt]
                                    )
                                VALUES (
                                    @product_id
                                    ,@clientType_id
                                    ,@price
                                    ,CURRENT_TIMESTAMP
                                    )
                                
                                SET @message = 'Registro creado con éxito.'
            
                            END
                            ELSE
                            BEGIN
                                SET @error = 1
                                SET @message = 'El SKU ingresado ya existe.'
                            END
                        END
            
                        IF (@process = 'productprice.edit')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El registro que quiere actualizar no existe.'
                            END
                            ELSE
                            BEGIN
            
                                IF(@verification IS NOT NULL)
                                BEGIN
            
                                    UPDATE ProductPrice 
                                    SET 
                                     [product_id]           = @product_id
                                    ,[clientType_id]        = @clientType_id
                                    ,[price]                = @price
                                    ,[updatedAt]            = CURRENT_TIMESTAMP
                                    WHERE id = @id
                                
                                    SET @message = 'Registro actualizado con éxito.'
                                END
                                ELSE
                                BEGIN
                                    SET @error = 1
                                    SET @message = 'El SKU ingresado ya existe.'
                                END
                            END
                        END
            
                        IF (@process = 'productprice.delete')
                        BEGIN
                                DELETE FROM ProductPrice WHERE id = @id;
                                SET @message = 'Registro Eliminado.'
                        END
            
                        IF (@process = 'productprice.get')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'No se encontró ningún registro.'
                            END
                            ELSE
                            BEGIN
                                SET @result = (SELECT
                                                 p.id
                                                ,p.product_id
                                                ,p.clientType_id
                                                ,p.[price]
                                                ,po.[name] AS product 
                                                ,ct.[name] AS clientType
                                                FROM ProductPrice AS p
                                                LEFT JOIN CT_ClientType AS ct ON ct.id = p.clientType_id
                                                LEFT JOIN Product       AS po ON po.id = p.product_id
                                                WHERE p.id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
            
                                SET @message = 'Registro encontrado'
                            END
                        END
            
                        IF (@process = 'productprice.list')
                        BEGIN
                            DECLARE @sql NVARCHAR(MAX) = 'SELECT 
                                                 p.id
                                                ,p.product_id
                                                ,p.clientType_id
                                                ,p.[price]
                                                ,po.[name] AS product
                                                ,ct.[name] AS clientType
                                                FROM ProductPrice AS p
                                                LEFT JOIN CT_ClientType AS ct ON ct.id = p.clientType_id
                                                LEFT JOIN Product       AS po ON po.id = p.product_id'
                            
                            
                            EXECUTE dbo.SP_Paginacion @pagina, @sql,@result = @result OUTPUT, @orden = 'p.createdAt DESC'
                            SET @message = 'Registros'
            
                            END
                        END
                END TRY
                BEGIN CATCH
                    SET @message = ERROR_MESSAGE();
            
                    UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    SET @error = 1
                    SET @message = 'Ocurrió un error al procesar la acción.'
                END CATCH 
            
                SELECT dbo.SPResponse(@error, @message, @result)
            
            END");

            migrationBuilder.Sql(@"
            CREATE OR ALTER PROCEDURE [dbo].[SP_Role] 
                @data NVARCHAR(max), 
                @process VARCHAR(max)
            AS 
            BEGIN
                DECLARE @error AS INT = 0
                DECLARE @result AS VARCHAR(max) 
                DECLARE @message AS VARCHAR(max) = ''
                DECLARE @idLog AS INT 
            
                BEGIN TRY 
                    INSERT INTO Log (mensaje, contenido, proceso) 
                    VALUES ('Role', @data, @process)
            
                    SET @idLog = SCOPE_IDENTITY();
            
                    DECLARE @id_rol AS INT
                    DECLARE @registros_por_pagina INT = 150
            
                    IF (@data = '' OR @data IS NULL)
                    BEGIN
                        SET @error = 1
                        SET @message = 'Error en parámetros enviados rol'
                    END
                    ELSE
                    BEGIN
                        -- global
                        DECLARE @id AS VARCHAR(max) = (SELECT dbo.gPayload(@data, '$.id'))
                        DECLARE @pagina AS INT = (SELECT dbo.gPayload(@data, '$.pagina'))
            
                        -- variables
                        DECLARE @name AS VARCHAR(max) = (SELECT dbo.gPayload(@data, '$.name'))
                        DECLARE @status AS VARCHAR(max) = (SELECT dbo.gPayload(@data, '$.status'))
                        DECLARE @modulo AS NVARCHAR(max) = (SELECT modulo FROM OPENJSON(@data, '$') WITH (modulo nvarchar(max) '$.modulo'));
            
                        -- validation
                        DECLARE @verification AS VARCHAR(MAX) = ISNULL((SELECT id FROM CT_Rol WITH (NOLOCK) WHERE id = @id), NULL)
            
                        IF (@process = 'rol.create')
                        BEGIN
            
                            SET @verification = (SELECT name FROM CT_Rol WHERE name = @name)
            
                            IF(@verification IS NULL)
                            BEGIN
                                INSERT INTO CT_Rol (name, status, createdAt)
                                VALUES (@name, @status, CURRENT_TIMESTAMP)
                                
                                SET @id_rol = SCOPE_IDENTITY()
            
                                INSERT INTO CT_Module(permission,createdAt,rol_id)
                                VALUES(@modulo,CURRENT_TIMESTAMP,@id_rol)
            
                                SET @message = 'Registro creado con éxito.'
            
                            END
                            ELSE
                            BEGIN
                                SET @error = 1
                                SET @message = 'El name del rol ingresado ya existe.'
                            END
                        END
            
                        IF (@process = 'rol.edit')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El registro que quiere actualizar no existe.'
                            END
                            ELSE
                            BEGIN
            
                                SET @verification = (SELECT name FROM CT_Rol WHERE name = @name AND id <> @id)
            
                                IF(@verification IS NULL)
                                BEGIN
            
                                    UPDATE CT_Rol 
                                    SET 
                                        name = @name,
                                        status = @status,
                                        updatedAt = CURRENT_TIMESTAMP
                                    WHERE id = @id
            
                                    DECLARE @verificationModulo AS VARCHAR(MAX) = ISNULL((SELECT id FROM CT_Module WITH (NOLOCK) WHERE rol_id = @id), NULL)
                                        
                                    IF (@verificationModulo IS NULL)
                                    BEGIN
                                        INSERT INTO CT_Module(permission,createdAt,updatedAt,rol_id)
                                        VALUES(@modulo,CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,@id)
                                    END
                                    ELSE
                                    BEGIN
                                        UPDATE CT_Module 
                                        SET 
                                            permission = @modulo,
                                            updatedAt = CURRENT_TIMESTAMP
                                        WHERE rol_id = @id
                                    END
                                
                                    SET @message = 'Registro actualizado con éxito.'
                                END
                                ELSE
                                BEGIN
                                    SET @error = 1
                                    SET @message = 'El name del rol ingresado ya existe.'
                                END
                            END
                        END
            
                        IF (@process = 'rol.delete')
                        BEGIN
                            DECLARE @UsuariosRol AS NVARCHAR(MAX) = ISNULL((SELECT top 1 id FROM CT_User WITH (NOLOCK) WHERE rol_id = @id), NULL)
                            IF(@UsuariosRol IS NULL)
                            BEGIN
                                DELETE FROM CT_Module where rol_id =@id
                                DELETE FROM CT_Rol WHERE id = @id;
                                SET @message = 'Registro Eliminado.'
                            END
                            ELSE
                            BEGIN
                                SET @error = 1
                                SET @message = 'No se pudo eliminar el rol, hay usuarios asociados.'
                            END
                        
                        END
            
            
                        IF (@process = 'rol.get')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'No se encontró ningún registro.'
                            END
                            ELSE
                            BEGIN
                                SET @result = (SELECT 
                                                *,
                                                permission = JSON_QUERY((SELECT permission FROM CT_Module AS modulo WITH(NOLOCK) WHERE rol_id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER))
                                                FROM CT_Rol  as rol 
                                                WITH (NOLOCK) 
                                                WHERE rol.id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
            
                                SET @message = 'Registro encontrado'
                            END
                        END
            
                        IF (@process = 'rol.list')
                        BEGIN
                            EXECUTE dbo.SP_Paginacion @pagina, 'SELECT *
                            FROM (
                                SELECT *, ROW_NUMBER() OVER (ORDER BY r.createdAt DESC) as RowNum
                                FROM CT_Rol r WITH(NOLOCK)
                            ) AS result', @result = @result OUTPUT, @orden = ' createdAt DESC'
                                        SET @message = 'Registros'
                                    END
                        END
                END TRY
                BEGIN CATCH
                    SET @message = ERROR_MESSAGE();
            
                    UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    SET @error = 1
                    SET @message = 'Ocurrió un error al procesar la acción.'
                END CATCH 
            
                SELECT dbo.SPResponse(@error, @message, @result)
            
            END");

            migrationBuilder.Sql(@"
            CREATE OR ALTER PROCEDURE [dbo].[SP_Sale]
                @data VARCHAR(MAX),
                @process VARCHAR(MAX)
            AS
            BEGIN
                DECLARE @idLog AS INT 
                DECLARE @error INT = 0
                DECLARE @result VARCHAR(MAX)
                DECLARE @message VARCHAR(MAX) = ''
            
                BEGIN TRY 
                INSERT INTO [Log]
                    (mensaje, contenido, proceso)
                VALUES
                    ('SP_Sale', @data, @process)
            
                -- OBTENEMOS EL ID DE LA TRANSACCION --
                SET @idLog = SCOPE_IDENTITY();
            
                
            
                    IF (@data = '' OR @data IS NULL)
                    BEGIN
                        SET @error = 1
                        SET @message = 'Error en los parámetros enviados'
                        UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    END
                    ELSE
                    BEGIN
                        -- Variables
                        DECLARE @id                     VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.id'))
                        DECLARE @pagina                          INT = (SELECT dbo.gPayload(@data, '$.pagina'))
                        DECLARE @client_id              VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.client_id'))
                        DECLARE @quantity                        INT = (SELECT dbo.gPayload(@data,'$.quantity'))
                        DECLARE @total                        DECIMAL(10, 2) = (SELECT dbo.gPayload(@data,'$.total'))
                        DECLARE @price                           DECIMAL(10, 2) = (SELECT dbo.gPayload(@data, '$.price'))
                        DECLARE @products                      INT = (SELECT dbo.gPayload(@data, '$.products'))
                        DECLARE @search                 VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))
            
                        DECLARE @sale_id INT = NULL
                        DECLARE @InsuficienteStock INT = 0;
            
            
                        IF (@process = 'sale.create')
                        BEGIN
                        SET @InsuficienteStock = 0;
            
                        -- Verificar si hay suficiente stock para cada producto
                        SELECT @InsuficienteStock = COUNT(*)
                        FROM OPENJSON(@data, '$.products') WITH (
                            product_id INT '$.id',
                            quantity INT '$.quantity'
                        ) saleProducts
                        LEFT JOIN (
                            -- Obtener el stock actual de cada producto
                            SELECT 
                                im.product_id, 
                                SUM(CASE WHEN im.movementType = 1 THEN im.quantity ELSE 0 END) - 
                                SUM(CASE WHEN im.movementType = 0 THEN im.quantity ELSE 0 END) AS StockDisponible
                            FROM InventoryMovement im
                            GROUP BY im.product_id
                        ) inv ON saleProducts.product_id = inv.product_id
                        WHERE saleProducts.quantity > ISNULL(inv.StockDisponible, 0); -- Si no hay stock, ISNULL lo pone en 0
            
                        -- Si hay productos sin suficiente stock, abortar la transacción
                        IF (@InsuficienteStock > 0)
                        BEGIN
                            SET @message = 'No hay suficiente stock para uno o más productos.'
                            GOTO TerminarScript;
                        END
            
                        -- Si hay stock suficiente, proceder con la venta
                        INSERT INTO Sale(
                            [client_id],
                            [total],
                            [createdAt]
                        )VALUES(
                            @client_id,
                            @total,
                            GETDATE()
                        );
            
                        SET @sale_id = SCOPE_IDENTITY();
            
                        IF (@sale_id IS NOT NULL)
                        BEGIN
                            -- Insertar detalle de venta
                            INSERT INTO SaleDetail(
                                [sale_id],
                                [product_id],
                                [quantity],
                                [price]
                            )SELECT @sale_id, product_id, quantity, price
                             FROM OPENJSON(@data, '$.products') WITH (
                                product_id INT '$.id',
                                quantity INT '$.quantity',
                                price DECIMAL(10, 2) '$.price'
                            );
            
                            -- Registrar egreso de inventario
                            INSERT INTO InventoryMovement(
                                product_id,
                                movementType,
                                quantity,
                                observation,
                                movementDate,
                                sale_id
                            )SELECT product_id, 0, quantity, 'Salida por venta', GETDATE(), @sale_id
                             FROM OPENJSON(@data, '$.products') WITH (
                                product_id INT '$.id',
                                quantity INT '$.quantity'
                            );
            
                            END
                            
                            SET @message = 'Registro creado con éxito.'
                        END
            
                        IF (@process = 'sale.edit')
                        BEGIN
                            BEGIN TRANSACTION;
            
                            SET @InsuficienteStock = 0;
            
                            -- Obtener los productos y cantidades actuales en la venta antes de la actualización
                            DECLARE @ProductosAnteriores TABLE (product_id INT, quantity INT);
            
                            INSERT INTO @ProductosAnteriores
                            SELECT product_id, quantity 
                            FROM SaleDetail 
                            WHERE sale_id = @sale_id;
            
                            -- Validar si los nuevos productos tienen suficiente stock
                            SELECT @InsuficienteStock = COUNT(*)
                            FROM OPENJSON(@data, '$.products') WITH (
                                product_id INT '$.id',
                                quantity INT '$.quantity'
                            ) saleProducts
                            LEFT JOIN (
                                -- Obtener el stock actual de cada producto incluyendo la cantidad que ya estaba reservada en esta venta
                                SELECT 
                                    im.product_id, 
                                    (SUM(CASE WHEN im.movementType = 1 THEN im.quantity ELSE 0 END) - 
                                     SUM(CASE WHEN im.movementType = 0 THEN im.quantity ELSE 0 END)) +
                                    (SELECT ISNULL(SUM(sd.quantity), 0) FROM SaleDetail sd WHERE sd.sale_id = @sale_id AND sd.product_id = im.product_id) 
                                    AS StockDisponible
                                FROM InventoryMovement im
                                GROUP BY im.product_id
                            ) inv ON saleProducts.product_id = inv.product_id
                            WHERE saleProducts.quantity > ISNULL(inv.StockDisponible, 0);
            
                            -- Si no hay suficiente stock, abortar la transacción
                            IF (@InsuficienteStock > 0)
                            BEGIN
                                ROLLBACK TRANSACTION;
                                SET @message = 'No hay suficiente stock para uno o más productos.'
                                GOTO TerminarScript;
                            END
            
                            -- Actualizar los datos generales de la venta
                            UPDATE Sale
                            SET client_id = @client_id,
                                total = @total
                            WHERE id = @sale_id;
            
                            -- Eliminar el detalle anterior de la venta
                            DELETE FROM SaleDetail WHERE sale_id = @sale_id;
            
                            -- Insertar el nuevo detalle de la venta
                            INSERT INTO SaleDetail(
                                [sale_id],
                                [product_id],
                                [quantity],
                                [price]
                            )SELECT @sale_id, product_id, quantity, price
                             FROM OPENJSON(@data, '$.products') WITH (
                                product_id INT '$.id',
                                quantity INT '$.quantity',
                                price DECIMAL(10, 2) '$.price'
                            );
            
                            -- Revertir el egreso anterior en el inventario (devolver productos antes de aplicar los nuevos)
                            INSERT INTO InventoryMovement (
                                product_id,
                                movementType,
                                quantity,
                                observation,
                                movementDate,
                                sale_id
                            )
                            SELECT product_id, 1, quantity, 'Reversión de venta actualizada', GETDATE(), @sale_id
                            FROM @ProductosAnteriores;
            
                            -- Registrar el nuevo egreso de inventario
                            INSERT INTO InventoryMovement(
                                product_id,
                                movementType,
                                quantity,
                                observation,
                                movementDate,
                                sale_id
                            )SELECT product_id, 0, quantity, 'Salida por actualización de venta', GETDATE(), @sale_id
                             FROM OPENJSON(@data, '$.products') WITH (
                                product_id INT '$.id',
                                quantity INT '$.quantity'
                            );
            
                            COMMIT TRANSACTION;
                          
                        END
            
                        IF (@process = 'sale.delete')
                        BEGIN
                                DELETE FROM Sale WHERE id = @id;
                                SET @message = 'Registro Eliminado.'
                        END
            
                        IF (@process = 'sale.get')
                        BEGIN
                            IF NOT EXISTS(SELECT id FROM Sale WHERE id = @id)
                            BEGIN
                                SET @error = 1
                                SET @message = 'No se encontró ningún registro.'
                            END
                            ELSE
                            BEGIN
                                SET @result = (SELECT
                                                p.*,
                                                ct.name as clientType
                                                FROM Client AS p
                                                LEFT JOIN CT_ClientType AS ct ON ct.id = p.clientType_id
                                                WHERE p.id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
            
                                SET @message = 'Registro encontrado'
                            END
                        END
            
                        IF (@process = 'sale.list')
                        BEGIN
                            DECLARE @sql NVARCHAR(MAX) = 'SELECT
                                                p.*,
                                                ct.name as clientType
                                                FROM Client AS p
                                                LEFT JOIN CT_ClientType AS ct ON ct.id = p.clientType_id'
                            
                            
                            EXECUTE dbo.SP_Paginacion @pagina, @sql,@result = @result OUTPUT, @orden = 'p.createdAt DESC'
                            SET @message = 'Registros'
            
                            END
                        END
                        TerminarScript:
                END TRY
                BEGIN CATCH
                    SET @message = ERROR_MESSAGE();
            
                    UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    SET @error = 1
                    SET @message = 'Ocurrió un error al procesar la acción.'
                END CATCH 
            
                SELECT dbo.SPResponse(@error, @message, @result)
            
            END");

            migrationBuilder.Sql(@"
            CREATE OR ALTER PROCEDURE [dbo].[SP_User]
                @data VARCHAR(MAX),
                @process VARCHAR(MAX)
            AS
            BEGIN
                DECLARE @idLog AS INT 
                DECLARE @error INT = 0
                DECLARE @result VARCHAR(MAX)
                DECLARE @message VARCHAR(MAX) = ''
            
                BEGIN TRY 
                INSERT INTO [Log]
                    (mensaje, contenido, proceso)
                VALUES
                    ('SP_user', @data, @process)
            
                -- OBTENEMOS EL ID DE LA TRANSACCION --
                SET @idLog = SCOPE_IDENTITY();
            
                
            
                    IF (@data = '' OR @data IS NULL)
                    BEGIN
                        SET @error = 1
                        SET @message = 'Error en los parámetros enviados'
                        UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    END
                    ELSE
                    BEGIN
            
            
                        -- Variables
                        DECLARE @id                 VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.id'))
                        DECLARE @pagina             INT          = (SELECT dbo.gPayload(@data, '$.pagina'))
                        DECLARE @user               VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.user'))
                        DECLARE @password           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.password'))
                        DECLARE @status             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.status'))
                        DECLARE @name               VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.name'))
                        DECLARE @surname            VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.surname'))
                        DECLARE @address            VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.address'))
                        DECLARE @phone              VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.phone'))
                        DECLARE @dui                VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.dui'))
                        DECLARE @email              VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.email'))
                        DECLARE @rol_id             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.rol_id'))
                        DECLARE @search             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))
                        DECLARE @formattedDate NVARCHAR(MAX) = '202501280208'; -- Fecha fija que debe coincidir con la usada en la inserción
                        DECLARE @generatedPassword NVARCHAR(MAX) = dbo.sha256(CONCAT(LOWER(@password), @formattedDate)); -- Encriptar contraseña ingresada
                        SET @password = @generatedPassword
                        -- Validación
                        DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id FROM CT_User WITH (NOLOCK) WHERE id = @id or user = @user), NULL)
            
                        IF (@process = 'user.create')
                        BEGIN
                            DECLARE @verificationUsuarioCreate AS BIT = (
                                SELECT CASE WHEN EXISTS(SELECT id FROM CT_User WITH (NOLOCK) WHERE user = @user) THEN 1 ELSE 0 END
                            )
                            DECLARE @verificationDuiCreate AS BIT = (
                                SELECT CASE WHEN EXISTS(SELECT id FROM CT_User WITH (NOLOCK) WHERE dui = @dui) THEN 1 ELSE 0 END
                            )
                            DECLARE @verificationCorreoCreate AS BIT = (
                                SELECT CASE WHEN EXISTS(SELECT id FROM CT_User WITH (NOLOCK) WHERE email = @email) THEN 1 ELSE 0 END
                            )
                            IF (@verificationUsuarioCreate = 1)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El user ingresado ya está en uso. Por favor, elija otro.'
                            END
                            ELSE IF(@verificationDuiCreate = 1)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El DUI ya está en uso. Por favor, elija otro.'
                            END
                            ELSE IF(@verificationCorreoCreate = 1)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El email ya está en uso. Por favor, elija otro.'
                            END
                            ELSE
                            BEGIN 
                                DECLARE @user_id INT;
            
                                INSERT INTO CT_User ([user], [password], status,name, surname,  
                                            [address], phone, dui, email, rol_id, createdAt)
                                VALUES (@user, @password, @status, @name, @surname,  
                                        @address, @phone, @dui, @email, @rol_id, CURRENT_TIMESTAMP);
            
                                SET @user_id = SCOPE_IDENTITY();
                                SET @message = 'Registro creado exitosamente.'
                            END
                        END
                    ELSE IF (@process = 'user.edit')
                        BEGIN
                            DECLARE @verificationUsuario AS BIT = (
                                SELECT CASE WHEN EXISTS(SELECT id FROM CT_User WITH (NOLOCK) WHERE id != @id AND user = @user) THEN 1 ELSE 0 END
                            )
                            DECLARE @verificationDui AS BIT = (
                                SELECT CASE WHEN EXISTS(SELECT id FROM CT_User WITH (NOLOCK) WHERE id != @id AND dui = @dui) THEN 1 ELSE 0 END
                            )
                            DECLARE @verificationCorreo AS BIT = (
                                SELECT CASE WHEN EXISTS(SELECT id FROM CT_User WITH (NOLOCK) WHERE id != @id AND email = @email) THEN 1 ELSE 0 END
                            )
            
                            IF (@verificationUsuario = 1)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El nombre de user ya está en uso. Por favor, elija otro.'
                            END
                            ELSE IF (@verificationDui = 1)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El DUI ya está en uso. Por favor, elija otro.'
                            END
                            ELSE IF (@verificationCorreo = 1)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El email electrónico ya está en uso. Por favor, elija otro.'
                            END
                            ELSE
                            BEGIN
                                    UPDATE CT_User
                                    SET [user]      = @user, 
                                        [password]  = @password, 
                                        [status]    = @status, 
                                        [name]      = @name, 
                                        [surname]   = @surname, 
                                        [address]   = @address, 
                                        [phone]     = @phone,
                                        [dui]       = @dui, 
                                        [email]     = @email, 
                                        [rol_id]    = @rol_id, 
                                        [updatedAt] = CURRENT_TIMESTAMP
                                    WHERE id = @id;
            
                                    SET @message = 'Registro actualizado exitosamente.'
                            END
                        END
                        ELSE IF (@process = 'user.delete')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El registro que desea eliminar no existe.'
                            END
                            ELSE
                            BEGIN
                                UPDATE CT_User
                                SET status = 0, updatedAt = CURRENT_TIMESTAMP
                                WHERE id = @id;
                                SET @message = 'user desactivado exitosamente.'
                            END
                        END
                        ELSE IF (@process = 'user.restore')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'El registro que desea restaurar no existe.'
                            END
                            ELSE
                            BEGIN
                                UPDATE CT_User
                                SET status = 1, updatedAt = CURRENT_TIMESTAMP
                                WHERE id = @id;
                                SET @message = 'user restaurado exitosamente.'
                            END
                        END
                        ELSE IF (@process = 'user.get')
                        BEGIN
                            IF (@verification IS NULL)
                            BEGIN
                                SET @error = 1
                                SET @message = 'No se encontró ningún registro.'
                            END
                            ELSE
                            BEGIN
                                SET @result = (SELECT * FROM CT_User AS us WITH (NOLOCK)
                                               WHERE us.id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
                                SET @message = ''
                            END
                        END
                        ELSE IF (@process = 'user.list')
                        BEGIN
                        DECLARE @sql VARCHAR(MAX) = 'SELECT us.id
                                                        , us.[user]
                                                        , us.password
                                                        , us.status
                                                        , us.address
                                                        , us.phone
                                                        , us.dui
                                                        , us.email
                                                        , rl.name AS rol 
                                                        , rl.id AS rol_id 
                                                        , RTRIM(CONCAT(us.name,'' '',us.surname)) AS nombre 
                                                        , us.createdAt
                                                        , us.updatedAt
                                                    FROM       CT_User  AS us WITH(NOLOCK) 
                                                    INNER JOIN CT_Rol   AS rl WITH(NOLOCK) on rl.id = us.rol_id
                                                    WHERE 1 = 1'
            
                        IF(@rol_id IS NOT NULL)
                        BEGIN
                                SET @sql = CONCAT(@sql, ' AND rl.id = ', @rol_id)
                        END
                        IF (@search IS NOT NULL)
                        BEGIN
                            SET @sql = @sql + ' AND (CONCAT(us.name, '' '', us.surname) LIKE ''%' + @search + '%'' OR us.user LIKE ''%' + @search + '%'' 
                                                OR us.dui LIKE ''%' + @search + '%'' OR us.email LIKE ''%' + @search + '%'' OR us.id LIKE ''%' + @search + '%'' OR rl.[name] LIKE ''%' + @search + '%'' '
                        END
            
                            EXECUTE dbo.SP_Paginacion @pagina, @sql, @result = @result OUTPUT, @orden = ' us.createdAt DESC'
                            SET @message = 'Registros'
                        END
                    END
                END TRY
            
                 BEGIN CATCH
                    SET @message = ERROR_MESSAGE();
            
                    UPDATE [Log] SET [error] = @message WHERE id = @idLog
            
                    SET @error = 1
                    SET @message = 'Ocurrió un error al procesar la acción.'
                END CATCH 
                SELECT dbo.SPResponse(@error,@message, @result)
            END");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // Eliminar procedimientos almacenados (Stored Procedures)
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS SP_admin");
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS SP_Catalogo");
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS SP_Client");
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS SP_IniciarSesion");
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS SP_InventoryMovement");
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS SP_Paginacion");
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS SP_Product");
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS SP_ProductPrice");
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS SP_Role");
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS SP_Sale");
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS SP_user");

            // Eliminar funciones (Scalar-valued Functions)
            migrationBuilder.Sql("DROP FUNCTION IF EXISTS dbo.gPayload");
            migrationBuilder.Sql("DROP FUNCTION IF EXISTS dbo.sha256");
            migrationBuilder.Sql("DROP FUNCTION IF EXISTS dbo.SPResponse");
        }
    }
}
