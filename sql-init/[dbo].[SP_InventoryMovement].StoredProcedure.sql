SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


ALTER   PROCEDURE [dbo].[SP_InventoryMovement]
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
        DECLARE @user_id            INT = (SELECT dbo.gPayload(@data, '$.user_id'))
        DECLARE @observation        VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.observation'))
        DECLARE @search             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))
        DECLARE @startDate          DATE = (SELECT dbo.gPayload(@data,'$.startDate'))
        DECLARE @endDate            DATE = (SELECT dbo.gPayload(@data,'$.endDate'))
        DECLARE @products           NVARCHAR(MAX)
        DECLARE @reporte            INT          = (SELECT dbo.gPayload(@data, '$.reporte'))

        -- Validación
        DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id
        FROM InventoryMovement WITH (NOLOCK)
        WHERE id = @id), NULL)
        SET @products = JSON_QUERY(@data,'$.products')

        DECLARE @InventoryMovement_Product TABLE (
            quantity INT
                ,
            price DECIMAL(10,2)
                ,
            product_id INT
                ,
            productStatus_id INT
                ,
            inventoryMovement_id INT 
            )
        INSERT INTO @InventoryMovement_Product
            (
            quantity
            ,price
            ,product_id
            ,productStatus_id
            ,inventoryMovement_id
            )
        SELECT
            tb.quantity
                , tb.price
                , tb.product_id
                , tb.productStatus_id
                , tb.inventoryMovement_id
        FROM OPENJSON(@products) WITH(
                quantity INT '$.quantity',
                price DECIMAL(10,2) '$.price',
                product_id INT '$.product_id',
                productStatus_id INT '$.productStatus_id',
                inventoryMovement_id INT '$.inventoryMovement_id'
            ) AS tb

        IF (@process = 'inventoryMovement.create')
            BEGIN

            IF(@verification IS NULL)
                BEGIN
                INSERT INTO InventoryMovement
                    (
                    movementType
                    ,observation
                    ,user_id
                    ,movementDate
                    )
                VALUES
                    (
                        @movementType
                        , @observation
                        , @user_id
                        , GETDATE()
                        )

                DECLARE @inventoryMovement_id INT = SCOPE_IDENTITY()

                INSERT INTO InventoryMovement_Product
                    (
                    quantity
                    ,price
                    ,product_id
                    ,productStatus_id
                    ,inventoryMovement_id
                    ,createdAt
                    )
                SELECT
                    quantity
                        , price
                        , product_id
                        , productStatus_id
                        , @inventoryMovement_id
                        , GETDATE()
                FROM @InventoryMovement_Product
                UPDATE p
                    SET stock = stock + i.totalQuantity, status = 1
                    FROM Product AS p
                    INNER JOIN (
                        SELECT product_id, SUM(quantity) AS totalQuantity
                    FROM @InventoryMovement_Product
                    WHERE productStatus_id <> 3
                    -- solo stock activo
                    GROUP BY product_id
                    ) i ON i.product_id = p.id;

                -- Registro en bitacora para identificar quien ingresa productos a inventario.
                INSERT INTO BT_InventoryMovement
                    (
                    jsonRespaldo
                    ,user_id
                    ,inventoryMovement_id
                    ,action
                    ,observation
                    ,createdAt
                    )
                SELECT
                    (SELECT
                        id as inventoryMovement_id,
                        products = (SELECT quantity, price, product_id, productStatus_id
                        FROM InventoryMovement_Product
                        WHERE inventoryMovement_id = @inventoryMovement_id
                        FOR JSON PATH)
                    FROM InventoryMovement
                    WHERE id = @inventoryMovement_id
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS jsonRespaldo
                        , @user_id
                        , @inventoryMovement_id as inventoryMovement_id
                        , 1 as action
                        , @observation
                        , GETDATE() as createdAt
                FROM InventoryMovement
                WHERE id = @inventoryMovement_id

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
                --Registro en bitacora para identificar quien edita productos a inventario.
                INSERT INTO BT_InventoryMovement
                    (
                    jsonRespaldo
                    ,user_id
                    ,inventoryMovement_id
                    ,action
                    ,observation
                    ,createdAt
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
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS jsonRespaldo
                        , @user_id
                        , @id as inventoryMovement_id
                        , 2 as action
                        , @observation
                        , GETDATE() as createdAt
                FROM InventoryMovement
                WHERE id = @id

                --Se resta la cantidad ingresada anteriormente de los productos modificados
                UPDATE p SET
                    stock = stock + (-ip.quantity)
                    ,updatedAt = GETDATE()
                    FROM Product AS p
                    INNER JOIN @InventoryMovement_Product AS i ON i.product_id = p.id
                    INNER JOIN InventoryMovement_Product AS ip ON ip.product_id= i.product_id
                    WHERE ip.inventoryMovement_id = @id and i.productStatus_id = 1--este sera usado para averia

                --Ahora se suma la cantidad con el nuevo valor
                UPDATE p SET
                    stock = stock + i.quantity
                    FROM Product AS p
                    INNER JOIN @InventoryMovement_Product AS i ON i.product_id = p.id 
                    WHERE 1 = 1 and i.productStatus_id = 1--este sera usado para averia

                --Se actualiza inventario 
                UPDATE p SET 
                        p.quantity = tb.quantity
                        ,p.price = tb.price
                    FROM InventoryMovement_Product as p
                    INNER JOIN @InventoryMovement_Product AS tb ON p.product_id = tb.product_id
                    WHERE  p.inventoryMovement_id = @id

                SET @message = 'Registro actualizado con éxito.'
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
                    p.id,
                    CASE WHEN p.movementType = 1 THEN 'INGRESO' ELSE 'VENTA' END AS movementType,
                    p.observation,
                    p.movementDate,
                    TotalVenta = (
                                            SELECT SUM(ip.quantity * ip.price)
                    FROM InventoryMovement_Product AS ip
                    WHERE ip.inventoryMovement_id = p.id
                                        ),
                    products = (
                                            SELECT
                        ip.product_id,
                        pe.name AS productName,
                        pe.[description] AS productDescription,
                        ip.productStatus_id,
                        ps.name AS productStatus,
                        SUM(ip.quantity) AS totalQuantity,
                        SUM(ip.quantity * ip.price) AS totalPrice
                    FROM InventoryMovement_Product AS ip
                        INNER JOIN Product AS pe ON pe.id = ip.product_id
                        LEFT JOIN CT_ProductStatus AS ps ON ps.id = ip.productStatus_id
                    WHERE ip.inventoryMovement_id = p.id
                    GROUP BY ip.product_id, pe.name, pe.[description], ip.productStatus_id, ps.name
                    FOR JSON PATH
                                        )
                FROM InventoryMovement AS p
                WHERE p.id = @id
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)

                SET @message = 'Registro encontrado'
            END
        END

        IF (@process = 'inventoryMovement.list')
            BEGIN
            DECLARE @sql NVARCHAR(MAX) = 'SELECT
                                                p2.id,
                                                CASE WHEN p2.movementType = 1 THEN ''INGRESO'' ELSE ''VENTA'' END AS movementType,
                                                p2.observation,
                                                p2.movementDate,
                                                TotalVenta = (
                                                    SELECT SUM(ip.quantity * ip.price)
                                                    FROM InventoryMovement_Product AS ip
                                                    WHERE ip.inventoryMovement_id = p2.id
                                                ),
                                            TotalVentaGeneral = ISNULL(SUM(
                                                (
                                                    SELECT SUM(ip.quantity * ip.price)
                                                    FROM InventoryMovement_Product AS ip
                                                    WHERE ip.inventoryMovement_id = p2.id
                                                      AND p2.movementType = 0
                                                )
                                            ) OVER (), 0),
                                                products = (
                                                    SELECT 
                                                        ip.product_id,
                                                        pe.name             AS productName,
                                                        pe.[description]    AS productDescription,
                                                        pe.sku,
                                                        ip.productStatus_id,
                                                        ps.name             AS productStatus,
                                                        SUM(ip.quantity)    AS totalQuantity,
                                                        SUM(ip.quantity * ip.price) AS totalPrice
                                                    FROM InventoryMovement_Product AS ip
                                                    INNER JOIN Product          AS pe ON pe.id = ip.product_id
                                                    LEFT  JOIN CT_ProductStatus AS ps ON ps.id = ip.productStatus_id
                                                    WHERE ip.inventoryMovement_id = p2.id  
                                                    GROUP BY ip.product_id, pe.name, pe.[description], ip.productStatus_id, ps.name, pe.sku
                                                    FOR JSON PATH
                                                ),
                                                -- Stock separado por tipo
                                                stockActivo = (
                                                    SELECT ISNULL(SUM(ip2.quantity), 0)
                                                    FROM InventoryMovement_Product ip2
                                                    WHERE ip2.inventoryMovement_id = p2.id
                                                      AND ip2.productStatus_id <> 3
                                                ),
                                                stockAveriado = (
                                                    SELECT ISNULL(SUM(ip3.quantity), 0)
                                                    FROM InventoryMovement_Product ip3
                                                    WHERE ip3.inventoryMovement_id = p2.id
                                                      AND ip3.productStatus_id = 3
                                                ),
                                                usuario = u.name + '' '' + u.surName
                                            FROM InventoryMovement AS p2
                                            LEFT JOIN CT_User AS u ON u.id = p2.user_id
                                            WHERE 1 = 1'
            IF (@search IS NOT NULL)
            BEGIN
                SET @sql = @sql + ' AND (p2.observation LIKE ''%' + @search + '%'' 
                                 OR u.name LIKE ''%' + @search + '%'' 
                                 OR u.surName LIKE ''%' + @search + '%'')'
            END
            IF @movementType IS NOT NULL 
                BEGIN
                SET @sql = @sql + ' AND p2.movementType = ' + CAST(@movementType AS varchar)
            END
            IF @startDate IS NOT NULL AND @endDate IS NOT NULL
                BEGIN
                SET @sql = @sql + ' AND CAST(p2.movementDate AS DATE) BETWEEN ''' + CAST(@startDate AS varchar) + ''' AND ''' + CAST(@endDate AS varchar) + ''''
            END


            IF @reporte IS NULL
                BEGIN
                EXECUTE dbo.SP_Paginacion @pagina, @sql,@result = @result OUTPUT, @orden = 'p2.movementDate DESC'
                SET @message = 'Registros'
            END
                ELSE
                BEGIN
                -- 1️⃣ Armamos tu SELECT dinámico con JSON PATH
                SET @sql = @sql + ' FOR JSON PATH';
                -- Si necesitas sin array wrapper:
                -- SET @sql = @sql + ' FOR JSON PATH, WITHOUT_ARRAY_WRAPPER';

                -- 2️⃣ Creamos un SQL que asigne el resultado JSON a @out
                DECLARE @sqlToExec NVARCHAR(MAX);
                SET @sqlToExec = 'SELECT @out = (' + @sql + ')';

                -- 3️⃣ Ejecutamos y capturamos el JSON real en @result
                EXEC sp_executesql 
                        @sqlToExec,
                        N'@out NVARCHAR(MAX) OUTPUT',
                        @out=@result OUTPUT;

                SET @message = 'Registros';
            END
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


