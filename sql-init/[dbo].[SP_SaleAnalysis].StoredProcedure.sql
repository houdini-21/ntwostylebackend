SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/**
 * ========================================
 * PROCEDURE: [dbo].[SP_SaleAnalysis]
 * ========================================
 * DESCRIPCIÓN: Permite consultar y analizar ventas con su estado (activas, anuladas, devueltas)
 *              
 * PARÁMETROS:
 *   @data        - JSON con parámetros de búsqueda
 *   @process     - Tipo de proceso a ejecutar
 *              - 'cancelled.list' : Lista todas las ventas anuladas
 *              - 'cancelled.details' : Detalle de una venta anulada específica
 *              - 'cancelled.by.date' : Ventas anuladas en un rango de fechas
 *              - 'cancelled.by.user' : Ventas anuladas por un usuario específico
 *              - 'sales.by.status' : Ventas agrupadas por estado
 *
 * AUTOR: Sistema de Anulación de Ventas (2026-04-18)
 * ========================================
 */

CREATE OR ALTER PROCEDURE [dbo].[SP_SaleAnalysis]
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
            ('SP_SaleAnalysis', @data, @process)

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
            DECLARE @saleId INT = (SELECT dbo.gPayload(@data, '$.saleId'))
            DECLARE @userId INT = (SELECT dbo.gPayload(@data, '$.userId'))
            DECLARE @pagina INT = (SELECT dbo.gPayload(@data, '$.pagina'))
            DECLARE @startDate DATETIME = (SELECT dbo.gPayload(@data, '$.startDate'))
            DECLARE @endDate DATETIME = (SELECT dbo.gPayload(@data, '$.endDate'))

            -- ========================================
            -- LISTAR TODAS LAS VENTAS ANULADAS
            -- ========================================
            IF (@process = 'cancelled.list')
            BEGIN
                DECLARE @sql_cancelled NVARCHAR(MAX) = '
                    SELECT 
                        s.id as saleId,
                        c.firstName + '' '' + c.lastName as clientName,
                        s.total as saleTotal,
                        s.cancelledAt as cancelDate,
                        u.user as cancelledByUser,
                        im.observation as cancellationReason,
                        s.createdAt as saleDate,
                        productCount = (
                            SELECT COUNT(DISTINCT ip.product_id)
                            FROM InventoryMovement_Product ip
                            WHERE ip.inventoryMovement_id = s.inventoryMovement_id
                        ),
                        productDetails = (
                            SELECT 
                                p.id as productId,
                                p.name as productName,
                                p.sku,
                                ip.quantity as restoreQuantity,
                                ip.price as unitPrice,
                                (ip.quantity * ip.price) as totalProductValue
                            FROM InventoryMovement_Product ip
                            INNER JOIN Product p ON ip.product_id = p.id
                            WHERE ip.inventoryMovement_id = s.inventoryMovement_id
                            FOR JSON PATH
                        )
                    FROM Sale s
                    INNER JOIN Client c ON s.client_id = c.id
                    INNER JOIN CT_SaleStatus ss ON s.saleStatus_id = ss.id
                    LEFT JOIN InventoryMovement im ON s.inventoryMovement_id = im.id
                    LEFT JOIN BT_InventoryMovement bt ON im.id = bt.inventoryMovement_id AND bt.action = 4
                    LEFT JOIN CT_User u ON bt.user_id = u.id
                    WHERE ss.name = ''ANULADA''
                    AND s.cancelledAt IS NOT NULL'

                EXECUTE dbo.SP_Paginacion @pagina, @sql_cancelled, @result = @result OUTPUT, @orden = 's.cancelledAt DESC'
                SET @message = 'Ventas anuladas'
            END

            -- ========================================
            -- DETALLE DE UNA VENTA ANULADA ESPECÍFICA
            -- ========================================
            ELSE IF (@process = 'cancelled.details')
            BEGIN
                IF (@saleId IS NULL OR @saleId = 0)
                BEGIN
                    SET @error = 1
                    SET @message = 'El ID de la venta es requerido.'
                    GOTO TerminarScript;
                END

                SET @result = (
                    SELECT 
                        s.id as saleId,
                        s.total as totalAmount,
                        s.createdAt as originalSaleDate,
                        s.cancelledAt as cancellationDate,
                        saleStatus = ss.name,
                        client = (
                            SELECT 
                                c.id,
                                c.firstName,
                                c.lastName,
                                c.email,
                                c.phone1,
                                c.addressA
                            FROM Client c
                            WHERE c.id = s.client_id
                            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
                        ),
                        originalMovement = (
                            SELECT 
                                id as movementId,
                                movementType = CASE WHEN movementType = 1 THEN 'INGRESO' ELSE 'EGRESO' END,
                                observation,
                                movementDate
                            FROM InventoryMovement
                            WHERE id = s.inventoryMovement_id
                            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
                        ),
                        cancellationDetails = (
                            SELECT
                                bt.id as auditId,
                                reverseMovementId = im.id,
                                cancelledByUser = u.[user],
                                cancellationDate = bt.createdAt,
                                comments = bt.observation,
                                reverseMovement = (
                                    SELECT 
                                        quantity,
                                        price,
                                        product_id,
                                        productName = p.name,
                                        sku = p.sku,
                                        (quantity * price) as totalValue
                                    FROM InventoryMovement_Product
                                    INNER JOIN Product p ON InventoryMovement_Product.product_id = p.id
                                    WHERE inventoryMovement_id = im.id
                                    FOR JSON PATH
                                )
                            FROM BT_InventoryMovement bt
                            INNER JOIN InventoryMovement im ON bt.inventoryMovement_id = im.id
                            LEFT JOIN CT_User u ON bt.user_id = u.id
                            WHERE bt.action = 4 
                            AND im.id != s.inventoryMovement_id
                            AND EXISTS (
                                SELECT 1 FROM InventoryMovement_Product ip2
                                WHERE ip2.inventoryMovement_id = s.inventoryMovement_id
                                AND ip2.product_id IN (
                                    SELECT product_id FROM InventoryMovement_Product 
                                    WHERE inventoryMovement_id = im.id
                                )
                            )
                            FOR JSON PATH
                        ),
                        products = (
                            SELECT 
                                p.id,
                                p.name as productName,
                                p.sku,
                                ip.quantity as originalQuantity,
                                ip.price as unitPrice,
                                (ip.quantity * ip.price) as totalValue,
                                currentStock = p.stock
                            FROM InventoryMovement_Product ip
                            INNER JOIN Product p ON ip.product_id = p.id
                            WHERE ip.inventoryMovement_id = s.inventoryMovement_id
                            FOR JSON PATH
                        )
                    FROM Sale s
                    INNER JOIN CT_SaleStatus ss ON s.saleStatus_id = ss.id
                    WHERE s.id = @saleId
                    AND ss.name = 'ANULADA'
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
                )

                IF @result IS NULL
                BEGIN
                    SET @error = 1
                    SET @message = 'La venta con ID ' + CAST(@saleId AS VARCHAR(10)) + ' no se encuentra anulada.'
                    GOTO TerminarScript;
                END

                SET @message = 'Detalle de venta anulada'
            END

            -- ========================================
            -- VENTAS ANULADAS EN RANGO DE FECHAS
            -- ========================================
            ELSE IF (@process = 'cancelled.by.date')
            BEGIN
                IF (@startDate IS NULL OR @endDate IS NULL)
                BEGIN
                    SET @error = 1
                    SET @message = 'Las fechas de inicio y fin son requeridas.'
                    GOTO TerminarScript;
                END

                DECLARE @sql_byDate NVARCHAR(MAX) = N'
                    SELECT 
                        s.id as saleId,
                        c.firstName + '' '' + c.lastName as clientName,
                        s.total as saleTotal,
                        s.cancelledAt as cancellationDate,
                        daysSinceCancellation = DATEDIFF(DAY, s.cancelledAt, GETDATE()),
                        productCount = (
                            SELECT COUNT(DISTINCT ip.product_id)
                            FROM InventoryMovement_Product ip
                            WHERE ip.inventoryMovement_id = s.inventoryMovement_id
                        )
                    FROM Sale s
                    INNER JOIN Client c ON s.client_id = c.id
                    INNER JOIN CT_SaleStatus ss ON s.saleStatus_id = ss.id
                    WHERE ss.name = ''ANULADA''
                    AND s.cancelledAt >= @pStartDate
                    AND s.cancelledAt <= @pEndDate'

                EXECUTE sp_executesql @sql_byDate, 
                    N'@pagina INT, @pStartDate DATETIME, @pEndDate DATETIME, @result VARCHAR(MAX) OUTPUT',
                    @pagina, @startDate, @endDate, @result OUTPUT

                SET @message = 'Ventas anuladas en rango de fechas'
            END

            -- ========================================
            -- VENTAS ANULADAS POR UN USUARIO ESPECÍFICO
            -- ========================================
            ELSE IF (@process = 'cancelled.by.user')
            BEGIN
                IF (@userId IS NULL OR @userId = 0)
                BEGIN
                    SET @error = 1
                    SET @message = 'El ID del usuario es requerido.'
                    GOTO TerminarScript;
                END

                DECLARE @sql_byUser NVARCHAR(MAX) = '
                    SELECT 
                        s.id as saleId,
                        c.firstName + '' '' + c.lastName as clientName,
                        s.total as saleTotal,
                        s.cancelledAt as cancellationDate,
                        cancelledByUser = u.usuario,
                        cancellationReason = im.observation,
                        productCount = (
                            SELECT COUNT(DISTINCT ip.product_id)
                            FROM InventoryMovement_Product ip
                            WHERE ip.inventoryMovement_id = s.inventoryMovement_id
                        )
                    FROM Sale s
                    INNER JOIN Client c ON s.client_id = c.id
                    INNER JOIN CT_SaleStatus ss ON s.saleStatus_id = ss.id
                    INNER JOIN InventoryMovement im ON s.inventoryMovement_id = im.id
                    INNER JOIN BT_InventoryMovement bt ON im.id = bt.inventoryMovement_id AND bt.action = 4
                    INNER JOIN CT_User u ON bt.user_id = u.id
                    WHERE ss.name = ''ANULADA''
                    AND bt.user_id = ' + CAST(@userId AS VARCHAR(10))

                EXECUTE dbo.SP_Paginacion @pagina, @sql_byUser, @result = @result OUTPUT, @orden = 's.cancelledAt DESC'
                SET @message = 'Ventas anuladas por usuario'
            END

            -- ========================================
            -- RESUMEN DE VENTAS POR ESTADO
            -- ========================================
            ELSE IF (@process = 'sales.by.status')
            BEGIN
                SET @result = (
                    SELECT 
                        status = ss.name,
                        totalSales = COUNT(DISTINCT s.id),
                        totalAmount = SUM(ABS(s.total)),
                        averageAmount = AVG(ABS(s.total)),
                        lastUpdated = MAX(s.cancelledAt) -- Para vendidas actualmente es NULL, pero sirve para anuladas
                    FROM Sale s
                    INNER JOIN CT_SaleStatus ss ON s.saleStatus_id = ss.id
                    GROUP BY ss.name
                    FOR JSON PATH
                )

                SET @message = 'Resumen de ventas por estado'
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
