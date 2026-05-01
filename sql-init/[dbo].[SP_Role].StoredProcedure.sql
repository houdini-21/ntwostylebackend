SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER   PROCEDURE [dbo].[SP_Role] 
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
            DECLARE @description AS VARCHAR(max) = (SELECT dbo.gPayload(@data, '$.description'))
            DECLARE @modulo AS NVARCHAR(max) = (SELECT modulo FROM OPENJSON(@data, '$') WITH (modulo nvarchar(max) '$.modulo'));

            -- validation
            DECLARE @verification AS VARCHAR(MAX) = ISNULL((SELECT id FROM CT_Rol WITH (NOLOCK) WHERE id = @id), NULL)

            IF (@process = 'rol.create')
            BEGIN

                SET @verification = (SELECT name FROM CT_Rol WHERE name = @name)

                IF(@verification IS NULL)
                BEGIN
                    INSERT INTO CT_Rol (name, status,description, createdAt)
                    VALUES (@name, @status,@description, CURRENT_TIMESTAMP)
                    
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
                            description = @description,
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

END
GO
