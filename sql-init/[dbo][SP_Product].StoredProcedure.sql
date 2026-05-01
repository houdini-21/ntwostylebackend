SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [dbo].[SP_Product]
    @data NVARCHAR(MAX),
    @process NVARCHAR(MAX)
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
        ('SP_Product', @data, @process)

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
        DECLARE @id                 INT = (SELECT dbo.gPayload(@data, '$.id'))
        DECLARE @pagina             INT = (SELECT dbo.gPayload(@data, '$.pagina'))
        DECLARE @name               VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.name'))
        DECLARE @description        VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.description'))
        DECLARE @path               VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.path'))
        DECLARE @productType_id     VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.productType_id'))
        DECLARE @productMaterial_id VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.productMaterial_id'))
        DECLARE @brand_id           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.brand_id'))
        DECLARE @color_id           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.color_id'))
        DECLARE @size_id            VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.size_id'))
        DECLARE @search             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))
        DECLARE @status             INT = (SELECT dbo.gPayload(@data, '$.status'))
        DECLARE @reporte            INT = (SELECT dbo.gPayload(@data, '$.reporte'))
        DECLARE @reporteCliente     INT = (SELECT dbo.gPayload(@data, '$.reporteCliente'))

        -- Generate SKU for new products
        DECLARE @sku VARCHAR(MAX)
        SET @sku = dbo.GenerarNuevoSKU(@productType_id, @brand_id);

        -- Validation variables
        DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id
        FROM Product WITH (NOLOCK)
        WHERE id = @id), NULL)
        DECLARE @sql NVARCHAR(MAX)

        -- ========================================
        -- PROCESO: PRODUCT.CREATE - Crear nuevo producto
        -- ========================================
        IF (@process = 'product.create')
            BEGIN
            IF (@verification IS NULL)
                BEGIN
                INSERT INTO Product
                    (
                    [sku],
                    [name],
                    [description],
                    [path],
                    [status],
                    [productType_id],
                    [productMaterial_id],
                    [brand_id],
                    [color_id],
                    [size_id],
                    [createdAt]
                    )
                VALUES
                    (
                        @sku,
                        @name,
                        @description,
                        @path,
                        @status,
                        @productType_id,
                        @productMaterial_id,
                        @brand_id,
                        @color_id,
                        @size_id,
                        CURRENT_TIMESTAMP
                    )

                SET @message = 'Registro creado con éxito.'
            END
                ELSE
                BEGIN
                SET @error = 1
                SET @message = 'El SKU ingresado ya existe.'
            END
        END

        -- ========================================
        -- PROCESO: PRODUCT.EDIT - Editar producto existente
        -- ========================================
        IF (@process = 'product.edit')
            BEGIN
            IF (@verification IS NULL)
                BEGIN
                SET @error = 1
                SET @message = 'El registro que quiere actualizar no existe.'
            END
                ELSE
                BEGIN
                IF (@verification IS NOT NULL)
                    BEGIN
                    UPDATE Product
                        SET
                            [name] = @name,
                            [description] = @description,
                            [status] = @status,
                            [productType_id] = @productType_id,
                            [productMaterial_id] = @productMaterial_id,
                            [brand_id] = @brand_id,
                            [color_id] = @color_id,
                            [size_id] = @size_id,
                            [updatedAt] = CURRENT_TIMESTAMP
                        WHERE id = @id

                    SET @message = 'Registro actualizado con éxito.'

                    -- Update path if provided
                    IF (@path IS NOT NULL)
                        BEGIN
                        UPDATE Product
                            SET [path] = @path
                            WHERE id = @id
                    END
                END
                    ELSE
                    BEGIN
                    SET @error = 1
                    SET @message = 'El SKU ingresado ya existe.'
                END
            END
        END

        -- ========================================
        -- PROCESO: PRODUCT.STATUS - Cambiar estado del producto
        -- ========================================
        IF (@process = 'product.status')
            BEGIN
            IF ((SELECT ISNULL(stock, 0)
                FROM Product
                WHERE id = @id) = 0 AND @status = 0)
                BEGIN
                UPDATE Product SET [status] = 0
                    WHERE id = @id;

                SET @message = 'Registro inactivado.'
            END
            IF (@status = 1)
                BEGIN
                UPDATE Product SET [status] = 1
                    WHERE id = @id;

                SET @message = 'Registro activado.'
            END
        END

        -- ========================================
        -- PROCESO: PRODUCT.GET - Obtener producto específico
        -- ========================================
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
                    p.id,
                    p.sku,
                    p.name,
                    p.[description],
                    p.stock,
                    p.[path],
                    p.[status],
                    pt.name AS ProductType,
                    pm.name AS ProductMaterial,
                    b.name AS Brand,
                    c.name AS Color,
                    s.name AS Size,
                    b.id AS brand_id,
                    c.id AS color_id,
                    pm.id AS productMaterial_id,
                    pt.id AS productType_id,
                    s.id AS size_id
                FROM Product AS p
                    LEFT JOIN CT_Brand AS b ON b.id = p.brand_id
                    LEFT JOIN CT_Color AS c ON c.id = p.color_id
                    LEFT JOIN CT_ProductMaterial AS pm ON pm.id = p.productMaterial_id
                    LEFT JOIN CT_ProductType AS pt ON pt.id = p.productType_id
                    LEFT JOIN CT_Size AS s ON s.id = p.size_id
                WHERE p.id = @id
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)

                SET @message = 'Registro encontrado'
            END
        END

        -- ========================================
        -- PROCESO: PRODUCT.LIST - Listar productos con filtros y paginación
        -- ========================================
        IF (@process = 'product.list')
            BEGIN
            SET @sql = 'SELECT
                                    p.id,
                                    p.sku,
                                    p.name,
                                    p.[description],
                                    p.[path],
                                    p.stock,
                                    p.[status],
                                    pt.name AS ProductType,
                                    pm.name AS ProductMaterial,
                                    b.name AS Brand,
                                    c.name AS Color,
                                    s.name AS Size
                                    FROM Product AS p
                                    LEFT JOIN CT_Brand AS b ON b.id = p.brand_id
                                    LEFT JOIN CT_Color AS c ON c.id = p.color_id
                                    LEFT JOIN CT_ProductMaterial AS pm ON pm.id = p.productMaterial_id
                                    LEFT JOIN CT_ProductType AS pt ON pt.id = p.productType_id
                                    LEFT JOIN CT_Size AS s ON s.id = p.size_id
                                    WHERE 1 = 1'

            -- Apply filters
            IF (@productMaterial_id IS NOT NULL)
                BEGIN
                SET @sql = CONCAT(@sql, ' AND pm.id = ', @productMaterial_id)
            END
            IF (@brand_id IS NOT NULL)
                BEGIN
                SET @sql = CONCAT(@sql, ' AND b.id = ', @brand_id)
            END
            IF (@color_id IS NOT NULL)
                BEGIN
                SET @sql = CONCAT(@sql, ' AND c.id = ', @color_id)
            END
            IF (@productType_id IS NOT NULL)
                BEGIN
                SET @sql = CONCAT(@sql, ' AND pt.id = ', @productType_id)
            END
            IF (@size_id IS NOT NULL)
                BEGIN
                SET @sql = CONCAT(@sql, ' AND s.id = ', @size_id)
            END
            IF (@status IS NOT NULL)
                BEGIN
                SET @sql = CONCAT(@sql, ' AND p.status = ', @status)
            END
            IF (@search IS NOT NULL)
                BEGIN
                SET @sql = @sql + ' AND p.name LIKE ''%' + @search + '%'' OR p.sku LIKE ''%' + @search + '%''
                                        OR p.description LIKE ''%' + @search + '%'''
            END

            IF @reporte IS NULL
                BEGIN
                EXECUTE dbo.SP_Paginacion
                        @pagina,
                        @sql,
                        @result = @result OUTPUT,
                        @orden = 'p.createdAt DESC';

                SET @message = 'Registros';
            END
                ELSE
                BEGIN
                IF (@reporteCliente IS NOT NULL)
                    BEGIN
                    SET @sql = @sql + ' AND stock > 0'
                END

                -- Build dynamic SELECT with JSON PATH
                SET @sql = @sql + ' FOR JSON PATH';

                -- Create SQL to assign JSON result to @out
                DECLARE @sqlToExec NVARCHAR(MAX);
                SET @sqlToExec = 'SELECT @out = (' + @sql + ')';

                -- Execute and capture JSON in @result
                EXEC sp_executesql
                        @sqlToExec,
                        N'@out NVARCHAR(MAX) OUTPUT',
                        @out = @result OUTPUT;

                SET @message = 'Registros';
            END
        END

        -- ========================================
        -- PROCESO: FACTURA.DETALLE - Obtener detalle de factura
        -- ========================================
        IF (@process = 'factura.detalle')
            BEGIN
            SET @result = (SELECT
                s.id AS venta_id,
                'NTWOSTYLE S.A. DE C.V.' AS empresa,
                'Urbanización Jardines de la Hacienda, Polígono A-3, Casa #20, Ciudad Merliot' AS direccion,
                '7188-1990' AS telefonoEmpresa,
                (c.firstName + ' ' + c.lastName) AS nombreCliente,
                SUM(ip.quantity * ip.price) AS totalGlobal,
                (
                SELECT
                    p.[description] AS descripcionProducto,
                    p.sku AS Sku,
                    ip.quantity AS cantidad,
                    ip.price AS precio,
                    (ip.quantity * ip.price) AS totalProducto
                FROM InventoryMovement_Product ip
                    INNER JOIN Product p ON ip.product_id = p.id
                WHERE ip.inventoryMovement_id = inv.id
                FOR JSON PATH
                                ) AS items
            FROM InventoryMovement AS inv
                INNER JOIN Sale AS s ON inv.id = s.inventoryMovement_id
                LEFT JOIN Client AS c ON c.id = s.client_id
                INNER JOIN InventoryMovement_Product AS ip ON inv.id = ip.inventoryMovement_id
            WHERE inv.id = CAST(@id AS VARCHAR(10))
            GROUP BY s.id, c.firstName, c.lastName, inv.id
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)

            SET @message = 'Registros'
        END
    END
    END TRY
    BEGIN CATCH
        -- Error handling
        SET @message = ERROR_MESSAGE();
        UPDATE [Log] SET [error] = @message WHERE id = @idLog
        SET @error = 1
        SET @message = 'Ocurrió un error al procesar la acción.'
    END CATCH

    -- Return response
    SELECT dbo.SPResponse(@error, @message, @result)

END
GO

select *
from Product