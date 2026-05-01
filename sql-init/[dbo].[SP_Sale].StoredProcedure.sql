-- ========================================
-- Stored Procedure: SP_Sale
-- Description: Handles all sales-related operations including creation, editing, deletion,
--              listing, returns, and cancellation with inventory management.
-- Parameters:
--   @data: JSON string containing operation parameters
--   @process: Operation type (sale.create, sale.edit, sale.delete, sale.get, sale.list, sale.return, sale.cancel)
-- Author: NTwoStyleDB Team
-- Created: Initial creation
-- Modified: Added sale.cancel process for sales cancellation with inventory reversal
-- ========================================

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [dbo].[SP_Sale]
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
        INSERT INTO [Log]
        (mensaje, contenido, proceso)
    VALUES
        ('SP_Sale', @data, @process)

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
        DECLARE @id                     VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.id'))
        DECLARE @pagina                 INT = (SELECT dbo.gPayload(@data, '$.pagina'))
        DECLARE @user_id                INT = (SELECT dbo.gPayload(@data, '$.user_id'))
        DECLARE @client_id              VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.client_id'))
        DECLARE @movementType           INT = (SELECT dbo.gPayload(@data, '$.movementType'))
        DECLARE @observation            VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.observation'))
        DECLARE @quantity               INT = (SELECT dbo.gPayload(@data,'$.quantity'))
        DECLARE @total                  DECIMAL(10, 2) = (SELECT dbo.gPayload(@data,'$.total'))
        DECLARE @price                  DECIMAL(10, 2) = (SELECT dbo.gPayload(@data, '$.price'))
        DECLARE @products               NVARCHAR(MAX)
        DECLARE @search                 VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))

        DECLARE @sale_id INT = NULL
        DECLARE @InsuficienteStock INT = 0;
        DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id
        FROM InventoryMovement WITH (NOLOCK)
        WHERE id = @id), NULL)
        SET @products = JSON_QUERY(@data,'$.products')

        -- Temporary table for product details
        DECLARE @InventoryMovement_Product TABLE (
            quantity INT,
            price DECIMAL(10,2),
            product_id INT,
            productStatus_id INT,
            inventoryMovement_id INT
            )

        -- Populate temporary table from JSON
        INSERT INTO @InventoryMovement_Product
            (
            quantity,
            price,
            product_id,
            productStatus_id,
            inventoryMovement_id
            )
        SELECT
            tb.quantity,
            tb.price,
            tb.product_id,
            tb.productStatus_id,
            tb.inventoryMovement_id
        FROM OPENJSON(@products) WITH(
                quantity INT '$.quantity',
                price DECIMAL(10,2) '$.price',
                product_id INT '$.product_id',
                productStatus_id INT '$.productStatus_id',
                inventoryMovement_id INT '$.inventoryMovement_id'
            ) AS tb

        -- ========================================
        -- PROCESO: SALE.CREATE - Crear nueva venta
        -- ========================================
        IF (@process = 'sale.create')
BEGIN
            -- Validaciones previas a cualquier INSERT
            IF (@user_id IS NULL OR @user_id = 0)
    BEGIN
                SET @error = 1
                SET @message = 'El usuario es requerido.'
                GOTO TerminarScript;
            END

            IF (@client_id IS NULL)
    BEGIN
                SET @error = 1
                SET @message = 'El cliente es requerido.'
                GOTO TerminarScript;
            END

            IF (@total IS NULL OR @total = 0)
    BEGIN
                SET @error = 1
                SET @message = 'El total de la venta es requerido.'
                GOTO TerminarScript;
            END

            IF NOT EXISTS (SELECT 1
            FROM @InventoryMovement_Product)
    BEGIN
                SET @error = 1
                SET @message = 'Debe enviar al menos un producto.'
                GOTO TerminarScript;
            END

            -- Validar que ningún producto venga sin productStatus_id
            IF EXISTS (
        SELECT 1
            FROM @InventoryMovement_Product
            WHERE productStatus_id IS NULL OR productStatus_id = 0
    )
    BEGIN
                SET @error = 1
                SET @message = 'Todos los productos deben tener un estado (productStatus_id).'
                GOTO TerminarScript;
            END

            -- Validar que ningún producto venga sin product_id
            IF EXISTS (
        SELECT 1
            FROM @InventoryMovement_Product
            WHERE product_id IS NULL OR product_id = 0
    )
    BEGIN
                SET @error = 1
                SET @message = 'Todos los productos deben tener un ID válido.'
                GOTO TerminarScript;
            END

            -- Validar que todos los productos existen
            IF EXISTS (
        SELECT 1
            FROM @InventoryMovement_Product imp
            WHERE NOT EXISTS (SELECT 1
            FROM Product
            WHERE id = imp.product_id)
    )
    BEGIN
                SET @error = 1
                SET @message = 'Uno o más productos no existen en el sistema.'
                GOTO TerminarScript;
            END

            -- Validar stock suficiente
            SET @InsuficienteStock = 0;
            SELECT @InsuficienteStock = COUNT(*)
            FROM @InventoryMovement_Product imp
                LEFT JOIN Product p ON p.id = imp.product_id
            WHERE imp.productStatus_id <> 3 -- No validar stock de averiados
                AND imp.quantity > ISNULL(p.stock, 0)

            IF (@InsuficienteStock > 0)
    BEGIN
                SET @error = 1
                SET @message = 'No hay suficiente stock para uno o más productos.'
                GOTO TerminarScript;
            END

            -- Todo validado, iniciar transacción
            BEGIN TRANSACTION

            INSERT INTO InventoryMovement
                (movementType, observation, user_id, movementDate)
            VALUES
                (@movementType, @observation, @user_id, GETDATE())

            DECLARE @inventoryMovement_id INT = SCOPE_IDENTITY()

            INSERT INTO InventoryMovement_Product
                (quantity, price, product_id, productStatus_id, inventoryMovement_id, createdAt)
            SELECT
                quantity, price, product_id, productStatus_id, @inventoryMovement_id, GETDATE()
            FROM @InventoryMovement_Product

            INSERT INTO Sale
                (client_id, total, inventoryMovement_id, createdAt)
            VALUES
                (@client_id, @total, @inventoryMovement_id, GETDATE())

            UPDATE p
        SET stock = stock - i.totalQuantity
        FROM Product AS p
                INNER JOIN (
            SELECT product_id, SUM(quantity) AS totalQuantity
                FROM @InventoryMovement_Product
                WHERE productStatus_id <> 3
                GROUP BY product_id
        ) i ON i.product_id = p.id

            INSERT INTO BT_InventoryMovement
                (jsonRespaldo, user_id, inventoryMovement_id, action, observation, createdAt)
            SELECT
                (SELECT
                    id as inventoryMovement_id,
                    products = (
                SELECT quantity, price, product_id, productStatus_id
                    FROM InventoryMovement_Product
                    WHERE inventoryMovement_id = @inventoryMovement_id
                    FOR JSON PATH
            )
                FROM InventoryMovement
                WHERE id = @inventoryMovement_id
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS jsonRespaldo,
                @user_id,
                @inventoryMovement_id,
                1,
                @observation,
                GETDATE()
            FROM InventoryMovement
            WHERE id = @inventoryMovement_id

            COMMIT TRANSACTION

            SET @message = 'Venta realizada con éxito.'
        END

        -- ========================================
        -- PROCESO: SALE.RETURN - Procesar devolución de venta
        -- ========================================
        IF (@process = 'sale.return')
        BEGIN
            -- Validaciones
            IF (@user_id IS NULL OR @user_id = 0)
        BEGIN
                SET @error = 1
                SET @message = 'El usuario es requerido.'
                GOTO TerminarScript;
            END

            IF (@total IS NULL OR @total = 0)
        BEGIN
                SET @error = 1
                SET @message = 'El total de la devolución es requerido.'
                GOTO TerminarScript;
            END

            IF NOT EXISTS (SELECT 1
            FROM @InventoryMovement_Product)
    BEGIN
                SET @error = 1
                SET @message = 'Debe enviar al menos un producto para devolver.'
                GOTO TerminarScript;
            END

            BEGIN TRANSACTION

            -- Crear movimiento de devolución
            INSERT INTO InventoryMovement
                (
                movementType, observation, user_id, movementDate
                )
            VALUES
                (
                    @movementType, @observation, @user_id, GETDATE()
    )

            DECLARE @inventoryMovement_return_id INT = SCOPE_IDENTITY()

            -- Insertar productos devueltos
            INSERT INTO InventoryMovement_Product
                (
                quantity, price, product_id,
                productStatus_id, inventoryMovement_id, createdAt
                )
            SELECT
                quantity, price, product_id,
                productStatus_id, @inventoryMovement_return_id, GETDATE()
            FROM @InventoryMovement_Product

            -- Registrar en Sale con total negativo
            INSERT INTO Sale
                (client_id, total, inventoryMovement_id, createdAt)
            VALUES
                (@client_id, @total * -1, @inventoryMovement_return_id, GETDATE())

            -- Devolver stock activo (excluye dañados)
            UPDATE p
    SET stock = stock + i.totalQuantity
    FROM Product AS p
                INNER JOIN (
        SELECT product_id, SUM(quantity) AS totalQuantity
                FROM @InventoryMovement_Product
                WHERE productStatus_id <> 3
                GROUP BY product_id
    ) i ON i.product_id = p.id

            -- Registrar averías devueltas en InventoryAdjustment
            IF EXISTS (SELECT 1
            FROM @InventoryMovement_Product
            WHERE productStatus_id = 3)
    BEGIN
                INSERT INTO InventoryAdjustment
                    (product_id, quantity, fromStatus_id, toStatus_id, reason, user_id, createdAt)
                SELECT
                    product_id, quantity,
                    1, 3, -- Activo → Avería
                    'Devolución con avería - mov #' + CAST(@inventoryMovement_return_id AS VARCHAR(10)),
                    @user_id, GETDATE()
                FROM @InventoryMovement_Product
                WHERE productStatus_id = 3
            END

            -- Bitácora
            INSERT INTO BT_InventoryMovement
                (
                jsonRespaldo, user_id, inventoryMovement_id,
                action, observation, createdAt
                )
            SELECT
                (SELECT
                    id as inventoryMovement_id,
                    products = (
                SELECT quantity, price, product_id, productStatus_id
                    FROM InventoryMovement_Product
                    WHERE inventoryMovement_id = @inventoryMovement_return_id
                    FOR JSON PATH
            )
                FROM InventoryMovement
                WHERE id = @inventoryMovement_return_id
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS jsonRespaldo,
                @user_id,
                @inventoryMovement_return_id,
                3, -- Acción 3 = devolución
                @observation,
                GETDATE()
            FROM InventoryMovement
            WHERE id = @inventoryMovement_return_id

            COMMIT TRANSACTION

            SET @message = 'Devolución realizada con éxito.'
        END

        -- ========================================
        -- PROCESO: SALE.EDIT - Editar venta existente
        -- ========================================
        IF (@process = 'sale.edit')
            BEGIN
            IF (@verification IS NULL)
                BEGIN
                SET @error = 1;
                SET @message = 'La venta que quiere actualizar no existe.';
            END
                ELSE
                BEGIN
                BEGIN TRANSACTION;

                -- 1. Validar stock disponible antes de modificar
                SET @InsuficienteStock = 0;
                SELECT @InsuficienteStock = COUNT(*)
                FROM @InventoryMovement_Product AS i
                    INNER JOIN Product AS p ON i.product_id = p.id
                    LEFT JOIN InventoryMovement_Product AS ip
                    ON ip.product_id = i.product_id
                        AND ip.inventoryMovement_id = @id
                WHERE (i.quantity > (ISNULL(p.stock,0) + ISNULL(ip.quantity,0)))
                    AND i.productStatus_id <> 3;

                IF (@InsuficienteStock > 0)
                    BEGIN
                    ROLLBACK TRANSACTION;
                    SET @message = 'No hay suficiente stock para uno o más productos.';
                    SET @error = 1
                    GOTO TerminarScript;
                END;

                -- 2. Registrar respaldo en bitácora antes de modificar
                INSERT INTO BT_InventoryMovement
                    (
                    jsonRespaldo,
                    user_id,
                    inventoryMovement_id,
                    action,
                    observation,
                    createdAt
                    )
                SELECT
                    (SELECT
                        id as inventoryMovement_id,
                        products = (SELECT quantity, price, product_id, productStatus_id
                        FROM InventoryMovement_Product
                        WHERE inventoryMovement_id = @id
                        FOR JSON PATH)
                    FROM InventoryMovement
                    WHERE id = @id
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS jsonRespaldo,
                    @user_id,
                    @id as inventoryMovement_id,
                    2 as action,
                    @observation,
                    GETDATE() as createdAt
                FROM InventoryMovement
                WHERE id = @id;

                -- 3. Devolver stock anterior (sumar lo descontado antes)
                UPDATE p SET
                        stock = stock + ip.quantity,
                        updatedAt = GETDATE()
                    FROM Product AS p
                    INNER JOIN InventoryMovement_Product AS ip ON ip.product_id = p.id
                    WHERE ip.inventoryMovement_id = @id
                    AND ip.productStatus_id <> 3;

                -- 4. Eliminar detalles anteriores
                DELETE FROM InventoryMovement_Product
                    WHERE inventoryMovement_id = @id;

                -- 5. Insertar nuevos detalles
                INSERT INTO InventoryMovement_Product
                    (
                    quantity,
                    price,
                    product_id,
                    productStatus_id,
                    inventoryMovement_id,
                    createdAt
                    )
                SELECT
                    quantity,
                    price,
                    product_id,
                    productStatus_id,
                    @id,
                    GETDATE()
                FROM @InventoryMovement_Product;

                -- 6. Actualizar stock con nuevas cantidades (restar)
                UPDATE p SET
                        stock = stock - i.quantity,
                        updatedAt = GETDATE()
                    FROM Product AS p
                    INNER JOIN @InventoryMovement_Product AS i ON i.product_id = p.id
                    WHERE i.productStatus_id <> 3;

                -- 7. Actualizar la venta (total, cliente, etc.)
                UPDATE Sale
                    SET client_id = @client_id,
                        total = @total
                    WHERE inventoryMovement_id = @id;

                COMMIT TRANSACTION;
                SET @message = 'Venta actualizada con éxito.';
            END
        END

        -- ========================================
        -- PROCESO: SALE.DELETE - Eliminar venta
        -- ========================================
        IF (@process = 'sale.delete')
            BEGIN
            IF (@verification IS NULL)
                BEGIN
                SET @error = 1
                SET @message = 'La venta que quiere eliminar no existe.'
            END
                ELSE
                BEGIN
                DELETE FROM Sale WHERE id = @id;
                SET @message = 'Registro Eliminado.'
            END
        END

        -- ========================================
        -- PROCESO: SALE.GET - Obtener venta específica
        -- ========================================
        IF (@process = 'sale.get')
            BEGIN
            IF (@verification IS NULL)
                BEGIN
                SET @error = 1
                SET @message = 'No se encontró ningún registro.'
            END
                ELSE
                BEGIN
                SET @result = (SELECT
                    p.id,
                    CASE WHEN p.movementType = 1 THEN 'INGRESO' ELSE 'VENTA' END as movementType,
                    p.observation,
                    p.movementDate,
                    products = (SELECT
                        quantity,
                        price,
                        product_id,
                        productName = p.name,
                        productDescription = p.description,
                        productStatus_id,
                        productStatus = ps.name
                    FROM InventoryMovement_Product AS ip
                        INNER JOIN Product AS p ON p.id = ip.product_id
                        LEFT JOIN CT_ProductStatus AS ps ON ps.id = ip.productStatus_id
                    WHERE ip.inventoryMovement_id = @id
                    FOR JSON PATH)
                FROM InventoryMovement AS p
                WHERE p.id = @id
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)

                SET @message = 'Registro encontrado'
            END
        END

        -- ========================================
        -- PROCESO: SALE.LIST - Listar ventas con paginación
        -- ========================================
        IF (@process = 'sale.list')
            BEGIN
            DECLARE @sql NVARCHAR(MAX) = 'SELECT
                                            	 p2.id
                                            	,CASE WHEN p2.movementType = 1 THEN ''INGRESO'' ELSE ''VENTA'' END as movementType
                                            	,p2.observation
                                            	,p2.movementDate
                                            	,products = (SELECT
                                            					quantity,
                                            					price,
                                            					product_id,
                                            					productName = pe.name,
                                            					productDescription = pe.description,
                                            					productStatus_id,
                                            					productStatus = ps.name
                                            					FROM InventoryMovement_Product AS ip
                                            					INNER JOIN Product AS pe ON pe.id = ip.product_id
                                            					LEFT JOIN CT_ProductStatus AS ps ON ps.id = ip.productStatus_id
                                            					WHERE ip.inventoryMovement_id = p2.id  FOR JSON PATH)
                                            FROM InventoryMovement AS p2'

            EXECUTE dbo.SP_Paginacion @pagina, @sql, @result = @result OUTPUT, @orden = 'p2.movementDate DESC'
            SET @message = 'Registros'
        END

        -- ========================================
        -- PROCESO: SALE.CANCEL - Anular venta con reversión de inventario
        -- ========================================
        IF (@process = 'sale.cancel')
            BEGIN
            -- Obtener información de la venta a anular
            DECLARE @saleToCancel_id INT = CAST(@id AS INT)
            DECLARE @originalSaleStatus INT = (SELECT saleStatus_id
            FROM Sale
            WHERE id = @saleToCancel_id)
            DECLARE @originalSaleInventoryMovement INT = (SELECT inventoryMovement_id
            FROM Sale
            WHERE id = @saleToCancel_id)
            DECLARE @saleAlreadyCancelled INT = (
                    SELECT COUNT(*)
            FROM Sale
            WHERE id = @saleToCancel_id
                AND saleStatus_id = (SELECT id
                FROM CT_SaleStatus
                WHERE name = 'ANULADA')
                )

            -- Validaciones previas
            IF (@saleToCancel_id IS NULL OR @saleToCancel_id = 0)
                BEGIN
                SET @error = 1
                SET @message = 'El ID de la venta es inválido.'
                GOTO TerminarScript;
            END

            IF (@originalSaleInventoryMovement IS NULL)
                BEGIN
                SET @error = 1
                SET @message = 'No se encontró el movimiento de inventario asociado a esta venta.'
                GOTO TerminarScript;
            END

            IF (@saleAlreadyCancelled > 0)
                BEGIN
                SET @error = 1
                SET @message = 'Esta venta ya fue anulada previamente.'
                GOTO TerminarScript;
            END

            BEGIN TRANSACTION

            -- 1. Crear movimiento de inventario INVERSO (ingreso para revertir la venta)
            INSERT INTO InventoryMovement
                (
                movementType,
                observation,
                [user_id],
                movementDate
                )
            VALUES
                (
                    1, -- 1 = ingreso (reverso de la venta que fue egreso/0)
                    'ANULACIÓN DE VENTA #' + CAST(@saleToCancel_id AS VARCHAR(10)) + '. ' + ISNULL(@observation, ''),
                    @user_id,
                    GETDATE()
                )

            DECLARE @cancelInventoryMovement_id INT = SCOPE_IDENTITY()

            -- 2. Copiar los productos del movimiento original al nuevo (reverso)
            INSERT INTO InventoryMovement_Product
                (
                quantity,
                price,
                product_id,
                productStatus_id,
                inventoryMovement_id,
                createdAt
                )
            SELECT
                quantity,
                price,
                product_id,
                productStatus_id,
                @cancelInventoryMovement_id,
                GETDATE()
            FROM InventoryMovement_Product
            WHERE inventoryMovement_id = @originalSaleInventoryMovement

            -- 3. Revertir el stock (sumar las cantidades vendidas)
            UPDATE p
                SET stock = stock + i.totalQuantity
                FROM Product AS p
                INNER JOIN (
                    SELECT product_id, SUM(quantity) AS totalQuantity
                FROM InventoryMovement_Product
                WHERE inventoryMovement_id = @originalSaleInventoryMovement
                    AND productStatus_id <> 3
                -- Solo afecta productos no dañados
                GROUP BY product_id
                ) i ON i.product_id = p.id

            -- 4. Marcar la venta original como ANULADA
            UPDATE Sale
                SET saleStatus_id = (SELECT id
            FROM CT_SaleStatus
            WHERE name = 'ANULADA'),
                    cancelledAt = GETDATE()
                WHERE id = @saleToCancel_id

            -- 5. Crear registro de anulación en bitácora
            INSERT INTO BT_InventoryMovement
                (
                jsonRespaldo,
                user_id,
                inventoryMovement_id,
                action,
                observation,
                createdAt
                )
            SELECT
                (SELECT
                    id as inventoryMovement_id,
                    originalSaleId = @saleToCancel_id,
                    originalInventoryMovementId = @originalSaleInventoryMovement,
                    products = (SELECT quantity, price, product_id, productStatus_id
                    FROM InventoryMovement_Product
                    WHERE inventoryMovement_id = @cancelInventoryMovement_id
                    FOR JSON PATH)
                FROM InventoryMovement
                WHERE id = @cancelInventoryMovement_id
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS jsonRespaldo,
                @user_id,
                @cancelInventoryMovement_id,
                4, -- action 4 para ANULACIÓN
                'Anulación de Venta #' + CAST(@saleToCancel_id AS VARCHAR(10)) + '. ' + ISNULL(@observation, ''),
                GETDATE()

            COMMIT TRANSACTION
            SET @message = 'Venta #' + CAST(@saleToCancel_id AS VARCHAR(10)) + ' anulada exitosamente. Inventario revertido.'
        END

    END
        TerminarScript:
    END TRY
    BEGIN CATCH
        -- Manejo de errores
        SET @message = ERROR_MESSAGE();
        UPDATE [Log] SET [error] = @message WHERE id = @idLog
        SET @error = 1
        SET @message = 'Ocurrió un error al procesar la acción.'
    END CATCH

    -- Retornar respuesta
    SELECT dbo.SPResponse(@error, @message, @result)

END
GO
