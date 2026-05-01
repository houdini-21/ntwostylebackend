-- ========================================
-- Stored Procedure: SP_Client
-- Description: Handles all client-related operations including creation, editing,
--              deletion, listing, and getting client information.
-- Parameters:
--   @data: JSON string containing operation parameters
--   @process: Operation type (client.create, client.edit, client.delete, client.get, client.list)
-- Author: NTwoStyleDB Team
-- Created: Initial creation
-- ========================================

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [dbo].[SP_Client]
    @data VARCHAR(MAX),
    @process VARCHAR(MAX)
AS
BEGIN
    -- ========================================
    -- DECLARACIONES INICIALES
    -- ========================================
    DECLARE @idLog AS INT
    DECLARE @error INT = 0
    DECLARE @result VARCHAR(MAX)
    DECLARE @message VARCHAR(MAX) = ''

    BEGIN TRY
        -- Log the operation start
        INSERT INTO [Log] (mensaje, contenido, proceso)
        VALUES ('SP_Client', @data, @process)

        -- Get the transaction ID
        SET @idLog = SCOPE_IDENTITY();

        -- ========================================
        -- VALIDACIÓN DE PARÁMETROS
        -- ========================================
        IF (@data = '' OR @data IS NULL)
        BEGIN
            SET @error = 1
            SET @message = 'Error en los parámetros enviados'
            UPDATE [Log] SET [error] = @message WHERE id = @idLog
        END
        ELSE
        BEGIN
            -- ========================================
            -- DECLARACIÓN DE VARIABLES LOCALES
            -- ========================================
            DECLARE @id                 VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.id'))
            DECLARE @pagina             INT = (SELECT dbo.gPayload(@data, '$.pagina'))
            DECLARE @firstName          VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.firstName'))
            DECLARE @lastName           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.lastName'))
            DECLARE @addressA           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.addressA'))
            DECLARE @email              VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.email'))
            DECLARE @dui                VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.dui'))
            DECLARE @nit                VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.nit'))
            DECLARE @passport           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.passport'))
            DECLARE @residentCard       VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.residentCard'))
            DECLARE @phone1             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.phone1'))
            DECLARE @phone2             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.phone2'))
            DECLARE @referencePoint     VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.referencePoint'))
            DECLARE @registrationNumber VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.registrationNumber'))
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
                IF (@verification IS NULL)
                BEGIN
                    SET @error = 1
                    SET @message = 'No se encontró ningún registro.'
                END
                ELSE
                BEGIN
                    DELETE FROM Client WHERE id = @id;
                    SET @message = 'Registro Eliminado.'
                END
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
GO
