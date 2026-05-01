SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER   PROCEDURE [dbo].[SP_admin]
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
		INSERT INTO Log
		(mensaje, contenido, proceso, usuario_id)
	VALUES
		(@SPName, @data, @process, @user_id);
		--PRINT(@SPName)
	
		SET @idLog = SCOPE_IDENTITY();

		IF(@TypeSP = 'SPdinamicSelect')
		BEGIN
		EXEC @SPName @data
	END;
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
					SELECT TOP 1
				[value]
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
GO
