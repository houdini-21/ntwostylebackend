SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[InventoryAdjustment]
(
	[id] [int] IDENTITY(1,1) NOT NULL,
	[product_id] [int] NOT NULL,
	[quantity] [int] NOT NULL,
	[fromStatus_id] [int] NOT NULL,
	[toStatus_id] [int] NOT NULL,
	[reason] [varchar](255) NULL,
	[user_id] [int] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[InventoryAdjustment] ADD PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[InventoryAdjustment] ADD  DEFAULT (getdate()) FOR [createdAt]
GO
ALTER TABLE [dbo].[InventoryAdjustment]  WITH CHECK ADD  CONSTRAINT [FK_InventoryAdjustment_CT_User_user_id] FOREIGN KEY([user_id])
REFERENCES [dbo].[CT_User] ([id])
GO
ALTER TABLE [dbo].[InventoryAdjustment] CHECK CONSTRAINT [FK_InventoryAdjustment_CT_User_user_id]
GO
ALTER TABLE [dbo].[InventoryAdjustment]  WITH CHECK ADD  CONSTRAINT [FK_InventoryAdjustment_FromStatus_fromStatus_id] FOREIGN KEY([fromStatus_id])
REFERENCES [dbo].[CT_ProductStatus] ([id])
GO
ALTER TABLE [dbo].[InventoryAdjustment] CHECK CONSTRAINT [FK_InventoryAdjustment_FromStatus_fromStatus_id]
GO
ALTER TABLE [dbo].[InventoryAdjustment]  WITH CHECK ADD  CONSTRAINT [FK_InventoryAdjustment_Product_product_id] FOREIGN KEY([product_id])
REFERENCES [dbo].[Product] ([id])
GO
ALTER TABLE [dbo].[InventoryAdjustment] CHECK CONSTRAINT [FK_InventoryAdjustment_Product_product_id]
GO
ALTER TABLE [dbo].[InventoryAdjustment]  WITH CHECK ADD  CONSTRAINT [FK_InventoryAdjustment_ToStatus_toStatus_id] FOREIGN KEY([toStatus_id])
REFERENCES [dbo].[CT_ProductStatus] ([id])
GO
ALTER TABLE [dbo].[InventoryAdjustment] CHECK CONSTRAINT [FK_InventoryAdjustment_ToStatus_toStatus_id]
GO
EXEC sys.sp_addextendedproperty @name=N'Descripcion', @value=N'Identificador único del ajuste de inventario.' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InventoryAdjustment', @level2type=N'COLUMN',@level2name=N'id'
GO
EXEC sys.sp_addextendedproperty @name=N'Descripcion', @value=N'Producto afectado por el ajuste.' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InventoryAdjustment', @level2type=N'COLUMN',@level2name=N'product_id'
GO
EXEC sys.sp_addextendedproperty @name=N'Descripcion', @value=N'Cantidad de unidades reclasificadas.' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InventoryAdjustment', @level2type=N'COLUMN',@level2name=N'quantity'
GO
EXEC sys.sp_addextendedproperty @name=N'Descripcion', @value=N'Estado original de los productos antes del ajuste.' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InventoryAdjustment', @level2type=N'COLUMN',@level2name=N'fromStatus_id'
GO
EXEC sys.sp_addextendedproperty @name=N'Descripcion', @value=N'Estado nuevo de los productos después del ajuste.' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InventoryAdjustment', @level2type=N'COLUMN',@level2name=N'toStatus_id'
GO
EXEC sys.sp_addextendedproperty @name=N'Descripcion', @value=N'Razón del ajuste de inventario (ej: Defecto detectado, Daño en almacén, etc).' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InventoryAdjustment', @level2type=N'COLUMN',@level2name=N'reason'
GO
EXEC sys.sp_addextendedproperty @name=N'Descripcion', @value=N'Usuario que realizó el ajuste.' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InventoryAdjustment', @level2type=N'COLUMN',@level2name=N'user_id'
GO
EXEC sys.sp_addextendedproperty @name=N'Descripcion', @value=N'Registra los ajustes de calidad realizados en el inventario, como reclasificación de productos de un estado a otro.' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InventoryAdjustment'
GO
