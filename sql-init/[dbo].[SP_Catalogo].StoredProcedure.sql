SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER   PROCEDURE [dbo].[SP_Catalogo]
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
        DECLARE @status AS VARCHAR(max) = (SELECT dbo.gPayload(@data, '$.status'))

        -- validation
        DECLARE @sqlVerification NVARCHAR(MAX);
        DECLARE @sqlVerificationResult NVARCHAR(MAX);
        DECLARE @params NVARCHAR(MAX) = '@id VARCHAR(MAX), @sqlVerificationResult VARCHAR(MAX) OUTPUT';

        SET @sqlVerification = N'SELECT @sqlVerificationResult = CAST(id AS VARCHAR(MAX)) 
                                     FROM ' + @table + ' WITH (NOLOCK) 
                                     WHERE id = @id';

        EXEC sp_executesql 
                @sqlVerification, 
                @params,  
                @id = @id, 
                @sqlVerificationResult = @sqlVerificationResult OUTPUT;

        DECLARE @verification AS VARCHAR(MAX) = ISNULL(@sqlVerificationResult, NULL);


        --verification code and name
        DECLARE @resultCode NVARCHAR(MAX);
        DECLARE @resultName NVARCHAR(MAX);
        DECLARE @sqlCode NVARCHAR(MAX);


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

        IF(@status IS NOT NULL)
            BEGIN

            SET @sqlInsert = CONCAT(
                    'INSERT INTO ', @table, 
                    ' (name,status,createdAt) VALUES (', 
                    QUOTENAME(@name, ''''), ',', 
                    QUOTENAME(@status, ''''), ', GETDATE())'
                )

            SET @sqlUpdate = N'UPDATE ' + @table + '
                                SET 
                                    name = '+ QUOTENAME(@name, '''') +'
                                    ,updatedAt = GETDATE()
                                    ,status = '+ @status +'
                                WHERE id = '   + @id

        END
            ELSE IF (@status IS NULL) 
            BEGIN

            SET @sqlInsert = CONCAT(
                    'INSERT INTO ', @table, 
                    ' (name,status,createdAt) VALUES (', 
                    QUOTENAME(@name, ''''), ',', 
                    QUOTENAME(@status, ''''), ', GETDATE())'
                )

            SET @sqlUpdate = N'UPDATE ' + @table + '
                                SET 
                                    name = '+ QUOTENAME(@name, '''') +'
                                    ,updatedAt = GETDATE()
                                WHERE id = '   + @id
        END
            ELSE
            BEGIN

            SET @sqlInsert = CONCAT(
                    'INSERT INTO ', @table, 
                    ' (name,status,createdAt) VALUES (', 
                    QUOTENAME(@name, ''''), ',', 
                    QUOTENAME(@status, ''''), ', GETDATE())'
                )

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



        -- sql Get data by id
        DECLARE @sqlGet NVARCHAR(MAX);
        DECLARE @sqlGetResult NVARCHAR(MAX);
        DECLARE @paramsGetResult as NVARCHAR(MAX) = N'@id INT, @sqlGetResult NVARCHAR(MAX) OUTPUT'
        SET @sqlGet = N'SELECT @sqlGetResult = (SELECT id, name, iif(status = 1, 1, 0) as status, createdAt, updatedAt FROM ' + @table + ' WITH (NOLOCK) WHERE id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)';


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

            IF(@resultName IS NOT NULL)
                    BEGIN
                SET @error = 1;

                IF(@resultName IS NOT NULL)
                        SET @message = ISNULL(@message + ' ', '') + 'El name ingresado ya existe.';
            END
                ELSE
                BEGIN
                IF (@verification IS NOT NULL)
                    BEGIN
                    EXEC sp_executesql @sqlUpdate
                    SET @message = 'Registro actualizado con éxito'
                END
                    ELSE
                    BEGIN
                    SET @error = 1
                    SET @message = ISNULL(@message + ' ', '') + 'El id ingresado no existe.';
                END
            END

        END


        IF (@permiso = 'delete')
            BEGIN
            IF (@verification IS NOT NULL)
                BEGIN
                -- Verificar si el registro tiene dependencias en otras tablas
                DECLARE @sqlCheckFK NVARCHAR(MAX) = '';
                DECLARE @fkCount INT = 0;
                DECLARE @fkCountResult NVARCHAR(MAX);

                SELECT @sqlCheckFK = @sqlCheckFK + 
                        'SELECT COUNT(*) FROM ' + OBJECT_NAME(fk.parent_object_id) + 
                        ' WITH(NOLOCK) WHERE ' + col.name + ' = ' + @id + ' UNION ALL '
                FROM sys.foreign_keys fk
                    INNER JOIN sys.foreign_key_columns fkc ON fk.object_id = fkc.constraint_object_id
                    INNER JOIN sys.columns col ON fkc.parent_column_id = col.column_id
                        AND col.object_id = fkc.parent_object_id
                WHERE OBJECT_NAME(fk.referenced_object_id) = @table;

                IF (@sqlCheckFK != '')
                    BEGIN
                    -- Remover el último UNION ALL
                    SET @sqlCheckFK = LEFT(@sqlCheckFK, LEN(@sqlCheckFK) - 10);

                    -- Sumar todos los resultados
                    SET @sqlCheckFK = 'SELECT @total = SUM(cnt) FROM (' + @sqlCheckFK + ') AS sub(cnt)';

                    EXEC sp_executesql @sqlCheckFK, 
                            N'@total INT OUTPUT', 
                            @total = @fkCount OUTPUT;
                END

                IF (@fkCount > 0)
                    BEGIN
                    SET @error = 1;
                    SET @message = 'No se puede eliminar este registro porque está siendo utilizado en otros registros.';
                END
                    ELSE
                    BEGIN
                    EXEC sp_executesql @sqlDelete;
                    SET @message = 'Registro eliminado con éxito.';
                END
            END
                ELSE
                BEGIN
                SET @error = 1
                SET @message = ISNULL(@message + ' ', '') + 'El id ingresado no existe.';
            END
        END

        IF (@permiso = 'get')
            BEGIN

            IF (@verification IS NOT NULL)
                BEGIN
                EXEC sp_executesql @sqlGet, @paramsGetResult, @id = @id, @sqlGetResult = @sqlGetResult OUTPUT;

                set @result = (@sqlGetResult)

                SET @message = ''
            END
                ELSE
                BEGIN
                SET @error = 1
                SET @message = ISNULL(@message + ' ', '') + 'El id ingresado no existe.';
            END

        END

        IF (@permiso = 'list')
            BEGIN
            set @Sql = (CONCAT('SELECT id, name, iif(status = 1, 1, 0) as status,createdAt, updatedAt FROM ',@table));
            EXECUTE dbo.SP_Paginacion @pagina, @Sql, @result = @result OUTPUT, @orden = " createdAt DESC "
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
GO
