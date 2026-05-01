SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/**
 * ========================================
 * PROCEDURE: [dbo].[SP_InventoryAdjustment]
 * ========================================
 * DESCRIPCIÓN: Maneja movimientos internos de reclasificación de estado
 *              en inventario (ej: pasar productos de Activo a Averia).
 *              
 * PARÁMETROS:
 *   @data        - JSON con datos del ajuste
 *   @process     - Tipo de proceso a ejecutar
 *              - 'adjustment.create' : Crear un ajuste de calidad
 *              - 'adjustment.list' : Listar ajustes realizados
 *              - 'adjustment.get' : Obtener detalle de ajuste específico
 *
 * CASOS DE USO:
 *   - Detectar productos defectuosos durante inspección
 *   - Rebajar productos por pérdida de condición
 *   - Reclasificar en función de auditorías de calidad
 *
 * AUTOR: Sistema de Inventario v2 (2026-04-18)
 * ========================================
 */

CREATE OR ALTER PROCEDURE [dbo].[SP_InventoryAdjustment]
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
        ('SP_InventoryAdjustment', @data, @process)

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
        DECLARE @products NVARCHAR(MAX)
        DECLARE @product_id INT = (SELECT dbo.gPayload(@data, '$.product_id'))
        DECLARE @quantity INT = (SELECT dbo.gPayload(@data, '$.quantity'))
        DECLARE @fromStatus INT = (SELECT dbo.gPayload(@data, '$.fromStatus'))
        DECLARE @toStatus INT = (SELECT dbo.gPayload(@data, '$.toStatus'))
        DECLARE @reason VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.reason'))
        DECLARE @user_id INT = (SELECT dbo.gPayload(@data, '$.user_id'))
        DECLARE @adjustmentId INT = (SELECT dbo.gPayload(@data, '$.adjustmentId'))
        DECLARE @pagina INT = (SELECT dbo.gPayload(@data, '$.Pagina'))
        DECLARE @startDate  DATE         = (SELECT dbo.gPayload(@data, '$.startDate'))
        DECLARE @endDate    DATE         = (SELECT dbo.gPayload(@data, '$.endDate'))
        DECLARE @reporte    INT          = (SELECT dbo.gPayload(@data, '$.Reporte'))
        DECLARE @origen VARCHAR(20) = (SELECT dbo.gPayload(@data, '$.origen'))

        -- ========================================
        -- CREAR AJUSTE DE CALIDAD
        -- ========================================
        SET @products = JSON_QUERY(@data, '$.products')
        DECLARE @AdjustmentProducts TABLE (
            product_id INT,
            quantity INT,
            fromStatus INT,
            toStatus INT,
            reason VARCHAR(255)
        )

        -- Si viene array de productos, lo parseamos; si no, usamos las variables individuales
        IF (@products IS NOT NULL)
        BEGIN
            INSERT INTO @AdjustmentProducts
                (product_id, quantity, fromStatus, toStatus, reason)
            SELECT product_id, quantity, fromStatus, toStatus, reason
            FROM OPENJSON(@products) WITH (
        product_id  INT             '$.product_id',
        quantity    INT             '$.quantity',
        fromStatus  INT             '$.fromStatus',
        toStatus    INT             '$.toStatus',
        reason      VARCHAR(255)    '$.reason'
        )
        END
        ELSE
        BEGIN
            -- Compatibilidad con llamada individual (no rompe lo que ya funciona)
            INSERT INTO @AdjustmentProducts
                (product_id, quantity, fromStatus, toStatus, reason)
            VALUES
                (@product_id, @quantity, @fromStatus, @toStatus, @reason)
        END

        IF (@process = 'adjustment.create')
        BEGIN
            -- Validaciones generales
            IF (@user_id IS NULL OR @user_id = 0)
            BEGIN
                SET @error = 1
                SET @message = 'El usuario es requerido para auditoría.'
                GOTO TerminarScript;
            END

            IF NOT EXISTS (SELECT 1
            FROM @AdjustmentProducts)
            BEGIN
                SET @error = 1
                SET @message = 'Debe enviar al menos un producto para ajustar.'
                GOTO TerminarScript;
            END

            -- Validar cada producto antes de iniciar transacción
            IF EXISTS (
                SELECT 1
            FROM @AdjustmentProducts
            WHERE product_id IS NULL OR product_id = 0
            )
            BEGIN
                SET @error = 1
                SET @message = 'Todos los productos deben tener un ID válido.'
                GOTO TerminarScript;
            END

            IF EXISTS (
                SELECT 1
            FROM @AdjustmentProducts
            WHERE quantity IS NULL OR quantity <= 0
            )
            BEGIN
                SET @error = 1
                SET @message = 'Todas las cantidades deben ser mayores a 0.'
                GOTO TerminarScript;
            END

            IF EXISTS (
                SELECT 1
            FROM @AdjustmentProducts
            WHERE fromStatus IS NULL OR toStatus IS NULL
            )
            BEGIN
                SET @error = 1
                SET @message = 'Los estados FROM y TO son requeridos en todos los productos.'
                GOTO TerminarScript;
            END

            -- Validar que todos los productos existen
            IF EXISTS (
                SELECT 1
            FROM @AdjustmentProducts ap
            WHERE NOT EXISTS (SELECT 1
            FROM Product
            WHERE id = ap.product_id)
            )
            BEGIN
                SET @error = 1
                SET @message = 'Uno o más productos especificados no existen.'
                GOTO TerminarScript;
            END

            -- Validar stock suficiente para cada producto
            IF EXISTS (
                SELECT 1
            FROM @AdjustmentProducts ap
                INNER JOIN Product p ON p.id = ap.product_id
            WHERE ap.quantity > p.stock
            )
            BEGIN
                SET @error = 1
                SET @message = 'Stock insuficiente en uno o más productos.'
                GOTO TerminarScript;
            END

            -- Validar que los estados existen
            IF EXISTS (
                SELECT 1
            FROM @AdjustmentProducts ap
            WHERE NOT EXISTS (SELECT 1
                FROM CT_ProductStatus
                WHERE id = ap.fromStatus)
                OR NOT EXISTS (SELECT 1
                FROM CT_ProductStatus
                WHERE id = ap.toStatus)
            )
            BEGIN
                SET @error = 1
                SET @message = 'Uno o más estados FROM/TO no existen.'
                GOTO TerminarScript;
            END

            -- Crear tabla si no existe
            IF NOT EXISTS (
                SELECT 1
            FROM INFORMATION_SCHEMA.TABLES
            WHERE TABLE_NAME = 'InventoryAdjustment'
            )
            BEGIN
                CREATE TABLE InventoryAdjustment
                (
                    id INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
                    product_id INT NOT NULL CONSTRAINT FK_InventoryAdjustment_Product_product_id
                                        FOREIGN KEY REFERENCES Product(id),
                    quantity INT NOT NULL,
                    fromStatus_id INT NOT NULL CONSTRAINT FK_InventoryAdjustment_FromStatus_fromStatus_id
                                        FOREIGN KEY REFERENCES CT_ProductStatus(id),
                    toStatus_id INT NOT NULL CONSTRAINT FK_InventoryAdjustment_ToStatus_toStatus_id
                                        FOREIGN KEY REFERENCES CT_ProductStatus(id),
                    reason VARCHAR(255) NULL,
                    user_id INT NOT NULL CONSTRAINT FK_InventoryAdjustment_CT_User_user_id
                                        FOREIGN KEY REFERENCES CT_User(id),
                    createdAt DATETIME NOT NULL DEFAULT GETDATE(),
                    updatedAt DATETIME NULL
                )
            END

            BEGIN TRANSACTION

            -- Tabla para capturar los IDs generados
            DECLARE @InsertedAdjustments TABLE (
                id INT,
                product_id INT,
                quantity INT,
                fromStatus INT,
                toStatus INT,
                reason VARCHAR(255)
            )

            -- Crear un movimiento padre para todo el lote
            INSERT INTO InventoryMovement
                (movementType, observation, user_id, movementDate)
            VALUES
                (
                    2,
                    'AJUSTE DE CALIDAD MÚLTIPLE: ' + CAST((SELECT COUNT(*)
                    FROM @AdjustmentProducts) AS VARCHAR(5)) + ' productos.',
                    @user_id,
                    GETDATE()
            )

            DECLARE @batchMovementId INT = SCOPE_IDENTITY()

            -- Insertar todos los ajustes
            -- (usamos MERGE para capturar los IDENTITY generados)
            DECLARE @cur_product_id  INT,
                    @cur_quantity    INT,
                    @cur_fromStatus  INT,
                    @cur_toStatus    INT,
                    @cur_reason      VARCHAR(255),
                    @cur_adjId       INT

            DECLARE adj_cursor CURSOR FOR
                SELECT product_id, quantity, fromStatus, toStatus, reason
            FROM @AdjustmentProducts

            OPEN adj_cursor
            FETCH NEXT FROM adj_cursor INTO @cur_product_id, @cur_quantity, @cur_fromStatus, @cur_toStatus, @cur_reason

            WHILE @@FETCH_STATUS = 0
            BEGIN
                -- Insertar ajuste individual
                INSERT INTO InventoryAdjustment
                    (product_id, quantity, fromStatus_id, toStatus_id, reason, user_id, createdAt)
                VALUES
                    (@cur_product_id, @cur_quantity, @cur_fromStatus, @cur_toStatus, @cur_reason, @user_id, GETDATE())

                SET @cur_adjId = SCOPE_IDENTITY()

                -- Descontar stock
                UPDATE Product
                SET stock     = stock - @cur_quantity,
                    updatedAt = GETDATE()
                WHERE id = @cur_product_id

                -- Movimiento salida (fromStatus)
                INSERT INTO InventoryMovement_Product
                    (quantity, price, product_id, productStatus_id, inventoryMovement_id, createdAt)
                VALUES
                    (@cur_quantity, 0, @cur_product_id, @cur_fromStatus, @batchMovementId, GETDATE())

                -- Movimiento entrada (toStatus)
                INSERT INTO InventoryMovement_Product
                    (quantity, price, product_id, productStatus_id, inventoryMovement_id, createdAt)
                VALUES
                    (@cur_quantity, 0, @cur_product_id, @cur_toStatus, @batchMovementId, GETDATE())

                -- Bitácora por producto
                INSERT INTO BT_InventoryMovement
                    (jsonRespaldo, user_id, inventoryMovement_id, action, observation, createdAt)
                SELECT
                    (SELECT
                        adjustmentId = @cur_adjId,
                        product_id   = @cur_product_id,
                        quantity     = @cur_quantity,
                        fromStatus   = (SELECT name
                        FROM CT_ProductStatus
                        WHERE id = @cur_fromStatus),
                        toStatus     = (SELECT name
                        FROM CT_ProductStatus
                        WHERE id = @cur_toStatus),
                        reason       = @cur_reason
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
                    @user_id,
                    @batchMovementId,
                    5,
                    'Ajuste de calidad #' + CAST(@cur_adjId AS VARCHAR(10)) + '. ' + ISNULL(@cur_reason, ''),
                    GETDATE()

                FETCH NEXT FROM adj_cursor INTO @cur_product_id, @cur_quantity, @cur_fromStatus, @cur_toStatus, @cur_reason
            END

            CLOSE adj_cursor
            DEALLOCATE adj_cursor

            COMMIT TRANSACTION

            -- Retornar el movimiento lote y cantidad de ajustes procesados
            SET @result = (
                SELECT
                batchMovementId     = @batchMovementId,
                totalAdjustments    = (SELECT COUNT(*)
                FROM @AdjustmentProducts)
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
            )
            SET @message = 'Ajuste de calidad realizado exitosamente. ' +
                        CAST((SELECT COUNT(*)
            FROM @AdjustmentProducts) AS VARCHAR(5)) +
                        ' producto(s) reclasificado(s).'
        END

        -- ========================================
            -- LISTAR AJUSTES REALIZADOS
            -- ========================================
    ELSE IF (@process = 'adjustment.list')
    BEGIN
            DECLARE @sql NVARCHAR(MAX) = '
            SELECT 
                src.adjustmentId,
                src.productId,
                src.productName,
                src.sku,
                src.stockActivo,
                src.stockAveriado,
                src.cantidadAjustada,
                src.fromStatus,
                src.toStatus,
                src.reason,
                src.origen,        -- INGRESO o AJUSTE MANUAL
                src.ajustadoPor,
                src.createdAt,
                src.imagePath
            FROM (
    
                -- =============================================
                -- FUENTE 1: Ajustes manuales (InventoryAdjustment)
                -- =============================================
                SELECT
                    adj.id                                      AS adjustmentId,
                    p.id                                        AS productId,
                    p.name                                      AS productName,
                    p.sku,
                    p.stock                                     AS stockActivo,
                    ISNULL((
                        SELECT SUM(imp.quantity)
                        FROM InventoryMovement_Product imp
                        WHERE imp.product_id       = p.id
                            AND imp.productStatus_id = 3
                    ), 0)                                       AS stockAveriado,
                    adj.quantity                                AS cantidadAjustada,
                    fs.name                                     AS fromStatus,
                    ts.name                                     AS toStatus,
                    adj.reason,
                    ''AJUSTE MANUAL''                           AS origen,
                    u.name + '' '' + u.surName                 AS ajustadoPor,
                    adj.createdAt,
                    p.path                                      AS imagePath
                FROM InventoryAdjustment adj
                INNER JOIN Product           p  ON adj.product_id    = p.id
                INNER JOIN CT_ProductStatus  fs ON adj.fromStatus_id = fs.id
                INNER JOIN CT_ProductStatus  ts ON adj.toStatus_id   = ts.id
                INNER JOIN CT_User           u  ON adj.user_id       = u.id
    
                UNION ALL
    
                -- =============================================
                -- FUENTE 2: Ingresos directos con avería
                -- (InventoryMovement_Product con productStatus_id = 3)
                -- =============================================
                SELECT
                    imp.id                                      AS adjustmentId,
                    p.id                                        AS productId,
                    p.name                                      AS productName,
                    p.sku,
                    p.stock                                     AS stockActivo,
                    ISNULL((
                        SELECT SUM(imp2.quantity)
                        FROM InventoryMovement_Product imp2
                        WHERE imp2.product_id       = p.id
                            AND imp2.productStatus_id = 3
                    ), 0)                                       AS stockAveriado,
                    imp.quantity                                AS cantidadAjustada,
                    ''Activo''                                  AS fromStatus,
                    ''Avería''                                  AS toStatus,
                    ''Ingreso directo con avería - mov #'' 
                        + CAST(im.id AS VARCHAR(10))            AS reason,
                    ''INGRESO''                                 AS origen,
                    u.name + '' '' + u.surName                 AS ajustadoPor,
                    imp.createdAt,
                    p.path                                      AS imagePath
                FROM InventoryMovement_Product imp
                INNER JOIN InventoryMovement im ON im.id  = imp.inventoryMovement_id
                INNER JOIN Product            p  ON p.id  = imp.product_id
                INNER JOIN CT_User            u  ON u.id  = im.user_id
                WHERE imp.productStatus_id = 3
                    AND im.movementType      = 1  -- Solo ingresos, no ajustes (para no duplicar)
    
            ) src
            WHERE 1 = 1'

            -- Filtro por producto
            IF (@product_id IS NOT NULL AND @product_id > 0)
        BEGIN
                SET @sql = @sql + ' AND src.productId = ' + CAST(@product_id AS VARCHAR(10))
            END

            -- Filtro por rango de fechas
            IF (@startDate IS NOT NULL AND @endDate IS NOT NULL)
        BEGIN
                SET @sql = @sql + ' AND CAST(src.createdAt AS DATE) BETWEEN ''' 
            + CAST(@startDate AS VARCHAR) + ''' AND ''' 
            + CAST(@endDate AS VARCHAR) + ''''
            END

            IF (@reporte IS NULL)
        BEGIN
                EXECUTE dbo.SP_Paginacion @pagina, @sql, 
            @result = @result OUTPUT, 
            @orden  = 'src.createdAt DESC'
                SET @message = 'Ajustes de inventario'
            END
        ELSE
        BEGIN
                SET @sql = @sql + ' ORDER BY src.createdAt DESC FOR JSON PATH'
                DECLARE @sqlToExecAdj NVARCHAR(MAX) = 'SELECT @out = (' + @sql + ')'
                EXEC sp_executesql @sqlToExecAdj, 
            N'@out NVARCHAR(MAX) OUTPUT', 
            @out = @result OUTPUT

                -- Protección si no hay registros
                IF @result IS NULL
            SET @result = '[]'

                SET @message = 'Ajustes de inventario'
            END
        END
    
                -- ========================================
                -- OBTENER DETALLE DE AJUSTE ESPECÍFICO
            -- ========================================
    ELSE IF (@process = 'adjustment.get')
    BEGIN
            IF (@adjustmentId IS NULL OR @adjustmentId = 0)
        BEGIN
                SET @error = 1
                SET @message = 'El ID del ajuste es requerido.'
                GOTO TerminarScript;
            END

            -- =============================================
            -- FUENTE 1: Ajuste manual (InventoryAdjustment)
            -- =============================================
            IF (@origen = 'AJUSTE MANUAL' OR @origen IS NULL)
        BEGIN
                SET @result = (
                SELECT
                    adj.id                                  AS adjustmentId,
                    'AJUSTE MANUAL'                         AS origen,
                    product = (
                    SELECT
                        p.id,
                        p.name,
                        p.sku,
                        p.description,
                        p.stock,
                        ISNULL((
                            SELECT SUM(imp.quantity)
                        FROM InventoryMovement_Product imp
                        WHERE imp.product_id       = p.id
                            AND imp.productStatus_id = 3
                        ), 0) AS stockAveriado
                    FROM Product p
                    WHERE p.id = adj.product_id
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
                ),
                    adjustment = (
                    SELECT
                        adj.quantity,
                        fromStatus  = fs.name,
                        toStatus    = ts.name,
                        adj.reason,
                        adjustedBy  = u.[user],
                        adj.createdAt
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
                ),
                    auditTrail = (
                    SELECT
                        bt.id,
                        action = CASE
                            WHEN bt.action = 1 THEN 'VENTA'
                            WHEN bt.action = 2 THEN 'EDICIÓN'
                            WHEN bt.action = 3 THEN 'DEVOLUCIÓN'
                            WHEN bt.action = 4 THEN 'ANULACIÓN'
                            WHEN bt.action = 5 THEN 'AJUSTE CALIDAD'
                            ELSE 'DESCONOCIDA'
                        END,
                        bt.createdAt,
                        usuario = u2.[user]
                    FROM BT_InventoryMovement bt
                        LEFT JOIN CT_User u2 ON bt.user_id = u2.id
                    WHERE bt.inventoryMovement_id IN (
                        SELECT im.id
                    FROM InventoryMovement im
                    WHERE im.observation LIKE '%Ajuste de calidad #' 
                            + CAST(adj.id AS VARCHAR(10)) + '%'
                    )
                    FOR JSON PATH
                )
                FROM InventoryAdjustment adj
                    INNER JOIN CT_ProductStatus fs ON adj.fromStatus_id = fs.id
                    INNER JOIN CT_ProductStatus ts ON adj.toStatus_id   = ts.id
                    INNER JOIN CT_User          u ON adj.user_id       = u.id
                WHERE adj.id = @adjustmentId
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        )
            END

    -- =============================================
    -- FUENTE 2: Ingreso directo con avería
    -- (InventoryMovement_Product)
    -- =============================================
    ELSE IF (@origen = 'INGRESO')
    BEGIN
                SET @result = (
            SELECT
                    imp.id                                  AS adjustmentId,
                    'INGRESO'                               AS origen,
                    product = (
                    SELECT
                        p.id,
                        p.name,
                        p.sku,
                        p.description,
                        p.stock,
                        ISNULL((
                            SELECT SUM(imp2.quantity)
                        FROM InventoryMovement_Product imp2
                        WHERE imp2.product_id       = p.id
                            AND imp2.productStatus_id = 3
                        ), 0) AS stockAveriado
                    FROM Product p
                    WHERE p.id = imp.product_id
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
                ),
                    adjustment = (
                    SELECT
                        imp.quantity,
                        fromStatus  = 'Activo',
                        toStatus    = 'Avería',
                        reason      = 'Ingreso directo con avería - mov #' 
                                        + CAST(im.id AS VARCHAR(10)),
                        adjustedBy  = u.[user],
                        createdAt   = imp.createdAt
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
                ),
                    -- El auditTrail viene del movimiento de ingreso completo
                    auditTrail = (
                    SELECT
                        bt.id,
                        action = CASE
                            WHEN bt.action = 1 THEN 'INGRESO'
                            WHEN bt.action = 2 THEN 'EDICIÓN'
                            WHEN bt.action = 3 THEN 'DEVOLUCIÓN'
                            WHEN bt.action = 4 THEN 'ANULACIÓN'
                            WHEN bt.action = 5 THEN 'AJUSTE CALIDAD'
                            ELSE 'DESCONOCIDA'
                        END,
                        bt.createdAt,
                        usuario = u2.[user]
                    FROM BT_InventoryMovement bt
                        LEFT JOIN CT_User u2 ON bt.user_id = u2.id
                    WHERE bt.inventoryMovement_id = im.id
                    FOR JSON PATH
                )
                FROM InventoryMovement_Product imp
                    INNER JOIN InventoryMovement im ON im.id = imp.inventoryMovement_id
                    INNER JOIN CT_User           u ON u.id  = im.user_id
                WHERE imp.id             = @adjustmentId
                    AND imp.productStatus_id = 3
                    AND im.movementType      = 1
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        )
            END

            IF @result IS NULL
    BEGIN
                SET @error = 1
                SET @message = 'El ajuste con ID ' + CAST(@adjustmentId AS VARCHAR(10)) + ' no existe.'
                GOTO TerminarScript;
            END
            SET @message = 'Detalle del ajuste'
        END

    ELSE
        BEGIN
            SET @error = 1
            SET @message = 'Proceso no reconocido: ' + @process
        END

        TerminarScript:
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
