USE [NTwoStyleDB]
GO
/****** Object:  UserDefinedFunction [dbo].[gPayload]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


                CREATE function [dbo].[gPayload](@json varchar(max),@value varchar(max) )returns varchar(max)
                as begin
	                declare @result as VARCHAR(max)
                    SET @result = ISNULL((SELECT  JSON_VALUE(@json, @value)),null)

                    return (@result)
                end
GO
/****** Object:  UserDefinedFunction [dbo].[sha256]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create   function [dbo].[sha256](@text varchar(max))returns varchar(max) as
begin
	return convert(varchar(max),hashbytes('SHA2_256',@text),2)
end
GO
/****** Object:  UserDefinedFunction [dbo].[SPResponse]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   FUNCTION [dbo].[SPResponse] (@error INT, @message VARCHAR(max), @result VARCHAR(max))
RETURNS VARCHAR(max)
AS 
BEGIN
    DECLARE @resultResponse AS NVARCHAR(max);

    SET @resultResponse = (
        SELECT 
            error = @error,
            message = @message,
            result = JSON_QUERY(@result)
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER,INCLUDE_NULL_VALUES
    );

    RETURN (@resultResponse);
END;
GO
/****** Object:  Table [dbo].[BT_InventoryMovement]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BT_InventoryMovement](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[jsonRespaldo] [nvarchar](max) NOT NULL,
	[user_id] [int] NOT NULL,
	[inventoryMovement_id] [int] NOT NULL,
	[createdAT] [datetime] NOT NULL,
	[action] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Client]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Client](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[firstName] [varchar](100) NOT NULL,
	[lastName] [varchar](100) NOT NULL,
	[addressA] [varchar](255) NOT NULL,
	[email] [varchar](100) NULL,
	[dui] [varchar](10) NULL,
	[nit] [varchar](17) NULL,
	[passport] [varchar](15) NULL,
	[residentCard] [varchar](20) NULL,
	[phone1] [varchar](9) NOT NULL,
	[phone2] [varchar](9) NULL,
	[referencePoint] [varchar](255) NULL,
	[registrationNumber] [varchar](50) NULL,
	[businessActivity] [varchar](50) NULL,
	[clientType_id] [int] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
 CONSTRAINT [PK_Client] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CT_Brand]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CT_Brand](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[name] [varchar](255) NOT NULL,
	[status] [bit] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CT_ClientType]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CT_ClientType](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[name] [varchar](50) NOT NULL,
	[status] [bit] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
 CONSTRAINT [PK_CT_ClientType_id] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CT_Color]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CT_Color](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[name] [varchar](255) NOT NULL,
	[status] [bit] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CT_Module]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CT_Module](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[permission] [nvarchar](max) NOT NULL,
	[rol_id] [int] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CT_ProductMaterial]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CT_ProductMaterial](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[name] [varchar](50) NOT NULL,
	[status] [bit] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CT_ProductStatus]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CT_ProductStatus](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[name] [varchar](255) NOT NULL,
	[status] [bit] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CT_ProductType]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CT_ProductType](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[name] [varchar](50) NOT NULL,
	[status] [bit] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CT_Rol]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CT_Rol](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[name] [varchar](255) NOT NULL,
	[status] [bit] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CT_Size]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CT_Size](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[name] [varchar](1) NOT NULL,
	[status] [bit] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CT_User]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CT_User](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[user] [varchar](100) NOT NULL,
	[password] [varchar](255) NOT NULL,
	[name] [varchar](255) NOT NULL,
	[surname] [varchar](255) NOT NULL,
	[address] [varchar](255) NOT NULL,
	[phone] [varchar](9) NOT NULL,
	[dui] [varchar](10) NOT NULL,
	[email] [varchar](100) NULL,
	[status] [bit] NOT NULL,
	[rol_id] [int] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[InventoryMovement]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[InventoryMovement](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[product_id] [int] NOT NULL,
	[movementType] [bit] NOT NULL,
	[quantity] [int] NOT NULL,
	[observation] [varchar](255) NULL,
	[sale_id] [int] NULL,
	[productStatus_id] [int] NULL,
	[movementDate] [datetime] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Log]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Log](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[mensaje] [nvarchar](max) NULL,
	[contenido] [nvarchar](max) NULL,
	[proceso] [nvarchar](max) NULL,
	[error] [varchar](max) NULL,
	[usuario_id] [int] NULL,
	[fechaCreacion] [datetime] NULL,
	[fechaActualizado] [datetime] NULL,
 CONSTRAINT [PK_Log] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Product]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Product](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[sku] [varchar](15) NOT NULL,
	[name] [varchar](100) NOT NULL,
	[description] [varchar](255) NOT NULL,
	[path] [nvarchar](max) NULL,
	[productType_id] [int] NOT NULL,
	[productMaterial_id] [int] NOT NULL,
	[brand_id] [int] NOT NULL,
	[color_id] [int] NOT NULL,
	[size_id] [int] NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ProductPrice]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ProductPrice](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[product_id] [int] NOT NULL,
	[clientType_id] [int] NOT NULL,
	[price] [decimal](10, 2) NOT NULL,
	[createdAt] [datetime] NOT NULL,
	[updatedAt] [datetime] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Sale]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Sale](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[client_id] [int] NOT NULL,
	[total] [decimal](10, 2) NOT NULL,
	[createdAt] [datetime] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[SaleDetail]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SaleDetail](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[sale_id] [int] NOT NULL,
	[product_id] [int] NOT NULL,
	[quantity] [int] NOT NULL,
	[price] [decimal](10, 2) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET IDENTITY_INSERT [dbo].[BT_InventoryMovement] ON 
GO
INSERT [dbo].[BT_InventoryMovement] ([id], [jsonRespaldo], [user_id], [inventoryMovement_id], [createdAT], [action]) VALUES (1, N'{"id":4,"product_id":2,"movementType":true,"quantity":100,"observation":"primer ingreso camisas nike","productStatus_id":1,"movementDate":"2025-02-08T09:16:34.337"}', 1, 4, CAST(N'2025-02-08T09:16:34.337' AS DateTime), NULL)
GO
INSERT [dbo].[BT_InventoryMovement] ([id], [jsonRespaldo], [user_id], [inventoryMovement_id], [createdAT], [action]) VALUES (2, N'{"id":4,"product_id":2,"movementType":true,"quantity":100,"observation":"primer ingreso camisas nike","productStatus_id":1,"movementDate":"2025-02-08T09:16:34.337"}', 1, 4, CAST(N'2025-02-08T09:22:44.583' AS DateTime), NULL)
GO
INSERT [dbo].[BT_InventoryMovement] ([id], [jsonRespaldo], [user_id], [inventoryMovement_id], [createdAT], [action]) VALUES (3, N'{"id":7,"product_id":2,"movementType":true,"quantity":100,"observation":"zapatos","productStatus_id":4,"movementDate":"2025-02-14T20:22:10.350"}', 1, 7, CAST(N'2025-02-14T20:22:10.350' AS DateTime), 1)
GO
INSERT [dbo].[BT_InventoryMovement] ([id], [jsonRespaldo], [user_id], [inventoryMovement_id], [createdAT], [action]) VALUES (4, N'{"id":8,"product_id":2,"movementType":true,"quantity":500,"observation":"zapatos","productStatus_id":4,"movementDate":"2025-02-14T20:22:58.137"}', 1, 8, CAST(N'2025-02-14T20:22:58.137' AS DateTime), 1)
GO
INSERT [dbo].[BT_InventoryMovement] ([id], [jsonRespaldo], [user_id], [inventoryMovement_id], [createdAT], [action]) VALUES (5, N'{"id":7,"product_id":2,"movementType":true,"quantity":100,"observation":"zapatos","productStatus_id":4,"movementDate":"2025-02-14T20:22:10.350"}', 1, 7, CAST(N'2025-02-14T20:23:10.277' AS DateTime), 2)
GO
SET IDENTITY_INSERT [dbo].[BT_InventoryMovement] OFF
GO
SET IDENTITY_INSERT [dbo].[Client] ON 
GO
INSERT [dbo].[Client] ([id], [firstName], [lastName], [addressA], [email], [dui], [nit], [passport], [residentCard], [phone1], [phone2], [referencePoint], [registrationNumber], [businessActivity], [clientType_id], [createdAt], [updatedAt]) VALUES (1, N'Jane', N'Smith', N'789 Oak St', N'jane.smith@example.com', N'12345678-9', N'0614-010101-123-4', NULL, NULL, N'123456789', NULL, N'Near the mall', N'REG12345', N'Retail', 1, CAST(N'2025-01-25T14:52:50.227' AS DateTime), NULL)
GO
INSERT [dbo].[Client] ([id], [firstName], [lastName], [addressA], [email], [dui], [nit], [passport], [residentCard], [phone1], [phone2], [referencePoint], [registrationNumber], [businessActivity], [clientType_id], [createdAt], [updatedAt]) VALUES (2, N'ACME Corp.', N'', N'Business St', N'contact@acme.com', NULL, N'0414-010101-987-6', NULL, NULL, N'987654321', NULL, NULL, N'REG67890', N'Manufacturing', 2, CAST(N'2025-01-25T14:52:50.227' AS DateTime), NULL)
GO
SET IDENTITY_INSERT [dbo].[Client] OFF
GO
SET IDENTITY_INSERT [dbo].[CT_Brand] ON 
GO
INSERT [dbo].[CT_Brand] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (1, N'Nike', 1, CAST(N'2025-01-25T14:51:59.020' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Brand] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (2, N'Adidas', 1, CAST(N'2025-01-25T14:51:59.020' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Brand] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (3, N'Puma', 1, CAST(N'2025-01-25T14:51:59.020' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Brand] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (4, N'Under Armour', 1, CAST(N'2025-01-25T14:51:59.020' AS DateTime), NULL)
GO
SET IDENTITY_INSERT [dbo].[CT_Brand] OFF
GO
SET IDENTITY_INSERT [dbo].[CT_ClientType] ON 
GO
INSERT [dbo].[CT_ClientType] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (1, N'Individual', 1, CAST(N'2025-01-25T14:52:46.843' AS DateTime), NULL)
GO
INSERT [dbo].[CT_ClientType] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (2, N'Corporate', 1, CAST(N'2025-01-25T14:52:46.843' AS DateTime), NULL)
GO
SET IDENTITY_INSERT [dbo].[CT_ClientType] OFF
GO
SET IDENTITY_INSERT [dbo].[CT_Color] ON 
GO
INSERT [dbo].[CT_Color] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (1, N'Red', 1, CAST(N'2025-01-25T14:52:08.743' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Color] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (2, N'Blue', 1, CAST(N'2025-01-25T14:52:08.743' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Color] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (3, N'Green', 1, CAST(N'2025-01-25T14:52:08.743' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Color] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (4, N'Black', 1, CAST(N'2025-01-25T14:52:08.743' AS DateTime), NULL)
GO
SET IDENTITY_INSERT [dbo].[CT_Color] OFF
GO
SET IDENTITY_INSERT [dbo].[CT_Module] ON 
GO
INSERT [dbo].[CT_Module] ([id], [permission], [rol_id], [createdAt], [updatedAt]) VALUES (1, N'{"rol.list": true,"rol.create": true,"rol.edit": true,"rol.delete": true,"brand.list": true,"brand.create": true,"brand.edit": true,"brand.delete": true,"clientType.list": true,"clientType.create": true,"tipoCliente.edit": true,"tipoCliente.delete": true,"size.list": true,"size.create": true,"size.edit": true,"size.delete": true,"productStatus.list": true,"productStatus.create": true,"productStatus.edit": true,"productStatus.delete": true,"productType.list": true,"productType.create": true,"productType.edit": true,"productType.delete": true,"user.list": true,"user.create": true,"user.edit": true,"user.delete": true,"productprice.list": true,"productprice.create": true,"productprice.edit": true,"productprice.delete": true,"inventorymovement.list": true,"inventorymovement.create": true,"inventorymovement.edit": true,"inventorymovement.delete": true,"inventorymovement.get": true,"sale.create": true,"sale.edit": true,"sale.delete": true, "sale.list":true, "sale.get": true,"product.create": true,"product.edit": true,"product.delete": true, "product.list":true, "product.get": true}', 1, CAST(N'2025-01-25T14:52:24.467' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Module] ([id], [permission], [rol_id], [createdAt], [updatedAt]) VALUES (2, N'{"rol.list": true,"rol.create": true,"rol.edit": true,"rol.delete": true,"brand.list": true,"brand.create": true,"brand.edit": true,"brand.delete": true,"clientType.list": true,"clientType.create": true,"tipoCliente.edit": true,"tipoCliente.delete": true,"size.list": true,"size.create": true,"size.edit": true,"size.delete": true,"productStatus.list": true,"productStatus.create": true,"productStatus.edit": true,"productStatus.delete": true,"productType.list": true,"productType.create": true,"productType.edit": true,"productType.delete": true,"user.list": true,"user.create": true,"user.edit": true,"user.delete": true,"productprice.list": true,"productprice.create": true,"productprice.edit": true,"productprice.delete": true,"inventorymovement.list": true,"inventorymovement.create": true,"inventorymovement.edit": true,"inventorymovement.delete": true,"inventorymovement.get": true,"sale.create": true,"sale.edit": true,"sale.delete": true, "sale.list":true, "sale.get": true,"product.create": true,"product.edit": true,"product.delete": true, "product.list":true, "product.get": true}', 2, CAST(N'2025-01-25T14:52:24.467' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Module] ([id], [permission], [rol_id], [createdAt], [updatedAt]) VALUES (3, N'{"rol.list": true,"rol.create": true,"rol.edit": true,"rol.delete": true,"brand.list": true,"brand.create": true,"brand.edit": true,"brand.delete": true,"clientType.list": true,"clientType.create": true,"tipoCliente.edit": true,"tipoCliente.delete": true,"size.list": true,"size.create": true,"size.edit": true,"size.delete": true,"productStatus.list": true,"productStatus.create": true,"productStatus.edit": true,"productStatus.delete": true,"productType.list": true,"productType.create": true,"productType.edit": true,"productType.delete": true,"user.list": true,"user.create": true,"user.edit": true,"user.delete": true,"productprice.list": true,"productprice.create": true,"productprice.edit": true,"productprice.delete": true,"inventorymovement.list": true,"inventorymovement.create": true,"inventorymovement.edit": true,"inventorymovement.delete": true,"inventorymovement.get": true,"sale.create": true,"sale.edit": true,"sale.delete": true, "sale.list":true, "sale.get": true,"product.create": true,"product.edit": true,"product.delete": true, "product.list":true, "product.get": true}', 3, CAST(N'2025-01-25T14:52:24.467' AS DateTime), NULL)
GO
SET IDENTITY_INSERT [dbo].[CT_Module] OFF
GO
SET IDENTITY_INSERT [dbo].[CT_ProductMaterial] ON 
GO
INSERT [dbo].[CT_ProductMaterial] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (1, N'Zatin', 1, CAST(N'2025-02-01T20:45:00.613' AS DateTime), NULL)
GO
INSERT [dbo].[CT_ProductMaterial] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (2, N'Lona', 1, CAST(N'2025-02-01T20:45:00.613' AS DateTime), NULL)
GO
INSERT [dbo].[CT_ProductMaterial] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (3, N'Algodon', 1, CAST(N'2025-02-01T20:45:00.613' AS DateTime), NULL)
GO
SET IDENTITY_INSERT [dbo].[CT_ProductMaterial] OFF
GO
SET IDENTITY_INSERT [dbo].[CT_ProductStatus] ON 
GO
INSERT [dbo].[CT_ProductStatus] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (1, N'Available', 1, CAST(N'2025-01-25T14:52:03.463' AS DateTime), NULL)
GO
INSERT [dbo].[CT_ProductStatus] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (2, N'Out of Stock', 1, CAST(N'2025-01-25T14:52:03.463' AS DateTime), NULL)
GO
INSERT [dbo].[CT_ProductStatus] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (3, N'Discontinued', 1, CAST(N'2025-01-25T14:52:03.463' AS DateTime), NULL)
GO
INSERT [dbo].[CT_ProductStatus] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (4, N'Obsoleto', 1, CAST(N'2025-01-26T12:00:02.120' AS DateTime), NULL)
GO
SET IDENTITY_INSERT [dbo].[CT_ProductStatus] OFF
GO
SET IDENTITY_INSERT [dbo].[CT_ProductType] ON 
GO
INSERT [dbo].[CT_ProductType] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (2, N'Camiseta', 1, CAST(N'2025-02-01T20:44:18.577' AS DateTime), NULL)
GO
INSERT [dbo].[CT_ProductType] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (3, N'Camisa', 1, CAST(N'2025-02-01T20:44:18.577' AS DateTime), NULL)
GO
INSERT [dbo].[CT_ProductType] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (4, N'Zapatos', 1, CAST(N'2025-02-01T20:44:18.577' AS DateTime), NULL)
GO
SET IDENTITY_INSERT [dbo].[CT_ProductType] OFF
GO
SET IDENTITY_INSERT [dbo].[CT_Rol] ON 
GO
INSERT [dbo].[CT_Rol] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (1, N'Admin', 1, CAST(N'2025-01-25T14:52:16.783' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Rol] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (2, N'User', 1, CAST(N'2025-01-25T14:52:16.783' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Rol] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (3, N'Manager', 1, CAST(N'2025-01-25T14:52:16.783' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Rol] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (5, N'Contador General', 0, CAST(N'2025-01-26T14:47:02.160' AS DateTime), CAST(N'2025-01-26T14:47:20.490' AS DateTime))
GO
SET IDENTITY_INSERT [dbo].[CT_Rol] OFF
GO
SET IDENTITY_INSERT [dbo].[CT_Size] ON 
GO
INSERT [dbo].[CT_Size] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (9, N'X', 0, CAST(N'2025-01-25T14:51:29.000' AS DateTime), CAST(N'2025-01-26T10:32:47.753' AS DateTime))
GO
INSERT [dbo].[CT_Size] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (10, N'M', 1, CAST(N'2025-01-25T14:51:29.000' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Size] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (11, N'L', 1, CAST(N'2025-01-25T14:51:29.000' AS DateTime), NULL)
GO
INSERT [dbo].[CT_Size] ([id], [name], [status], [createdAt], [updatedAt]) VALUES (16, N'g', 1, CAST(N'2025-01-26T10:20:50.050' AS DateTime), CAST(N'2025-01-26T14:19:26.493' AS DateTime))
GO
SET IDENTITY_INSERT [dbo].[CT_Size] OFF
GO
SET IDENTITY_INSERT [dbo].[CT_User] ON 
GO
INSERT [dbo].[CT_User] ([id], [user], [password], [name], [surname], [address], [phone], [dui], [email], [status], [rol_id], [createdAt], [updatedAt]) VALUES (1, N'admin', N'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', N'Admin', N'User', N'123 Main St', N'123456789', N'12345678-9', N'admin@example.com', 0, 1, CAST(N'2025-01-25T14:52:38.460' AS DateTime), CAST(N'2025-01-30T20:18:05.127' AS DateTime))
GO
INSERT [dbo].[CT_User] ([id], [user], [password], [name], [surname], [address], [phone], [dui], [email], [status], [rol_id], [createdAt], [updatedAt]) VALUES (2, N'johndoe', N'password456', N'John', N'Doe', N'456 Elm St', N'987654321', N'87654321-0', N'john.doe@example.com', 1, 2, CAST(N'2025-01-25T14:52:38.460' AS DateTime), NULL)
GO
INSERT [dbo].[CT_User] ([id], [user], [password], [name], [surname], [address], [phone], [dui], [email], [status], [rol_id], [createdAt], [updatedAt]) VALUES (7, N'regis', N'0CA9A9977B83EB3D012C2581069CF95A6F49EE5DB611A73609122BF13E2AA045', N'Admin', N'User', N'CIUDAD DE PRUEBA', N'73343425', N'060981800', N'admin@example.com', 1, 1, CAST(N'2025-01-27T19:46:30.020' AS DateTime), NULL)
GO
INSERT [dbo].[CT_User] ([id], [user], [password], [name], [surname], [address], [phone], [dui], [email], [status], [rol_id], [createdAt], [updatedAt]) VALUES (8, N'maria', N'2F1B3ADAB1BF77234BB50E57616723049D64FE03BD23C5C161BFDF50375E3254', N'Admin', N'User', N'CIUDAD DE PRUEBA', N'73343425', N'060981800', N'admin@example.com', 1, 1, CAST(N'2025-01-27T20:05:59.927' AS DateTime), NULL)
GO
INSERT [dbo].[CT_User] ([id], [user], [password], [name], [surname], [address], [phone], [dui], [email], [status], [rol_id], [createdAt], [updatedAt]) VALUES (9, N'jorge', N'CC621E03869758F81BD82EADE53F3626386FF73143A500B24AAA4B272E413CAE', N'Admin', N'User', N'CIUDAD DE PRUEBA', N'73343425', N'060981800', N'admin@example.com', 1, 1, CAST(N'2025-01-27T20:10:57.490' AS DateTime), NULL)
GO
INSERT [dbo].[CT_User] ([id], [user], [password], [name], [surname], [address], [phone], [dui], [email], [status], [rol_id], [createdAt], [updatedAt]) VALUES (10, N'regis.valdivieso', N'CC621E03869758F81BD82EADE53F3626386FF73143A500B24AAA4B272E413CAE', N'Cajero', N'User', N'CIUDAD DE PRUEBA', N'73343425', N'060981800', N'admin@example.com', 1, 1, CAST(N'2025-01-27T21:43:59.233' AS DateTime), NULL)
GO
INSERT [dbo].[CT_User] ([id], [user], [password], [name], [surname], [address], [phone], [dui], [email], [status], [rol_id], [createdAt], [updatedAt]) VALUES (11, N'string', N'C9BBA3DBB1CFE5E87F2D1DDB5BB440514476865EDD6C82296D836794CB77F359', N'Regis Steve', N'Valdivieso Menjivar', N'string', N'string', N'string', N'string', 1, 2, CAST(N'2025-01-30T20:12:40.177' AS DateTime), CAST(N'2025-01-30T20:25:45.890' AS DateTime))
GO
SET IDENTITY_INSERT [dbo].[CT_User] OFF
GO
SET IDENTITY_INSERT [dbo].[InventoryMovement] ON 
GO
INSERT [dbo].[InventoryMovement] ([id], [product_id], [movementType], [quantity], [observation], [sale_id], [productStatus_id], [movementDate]) VALUES (4, 2, 1, 96, N'4 productos estaban malos', NULL, 2, CAST(N'2025-02-08T09:16:34.337' AS DateTime))
GO
INSERT [dbo].[InventoryMovement] ([id], [product_id], [movementType], [quantity], [observation], [sale_id], [productStatus_id], [movementDate]) VALUES (6, 2, 0, 20, N'Salida por venta', 1, NULL, CAST(N'2025-02-14T20:02:14.507' AS DateTime))
GO
INSERT [dbo].[InventoryMovement] ([id], [product_id], [movementType], [quantity], [observation], [sale_id], [productStatus_id], [movementDate]) VALUES (7, 2, 1, 500, N'zapatos', NULL, 4, CAST(N'2025-02-14T20:22:10.350' AS DateTime))
GO
INSERT [dbo].[InventoryMovement] ([id], [product_id], [movementType], [quantity], [observation], [sale_id], [productStatus_id], [movementDate]) VALUES (8, 2, 1, 500, N'zapatos', NULL, 4, CAST(N'2025-02-14T20:22:58.137' AS DateTime))
GO
SET IDENTITY_INSERT [dbo].[InventoryMovement] OFF
GO
SET IDENTITY_INSERT [dbo].[Log] ON 
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1, N'CT_Size', N'{"name":"XL","status":1,"createdAt":"2025-01-01"}', N'size.create', NULL, NULL, CAST(N'2025-01-26T09:54:14.500' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (2, N'CT_Size', N'{"name":"XL","status":1,"createdAt":"2025-01-01"}', N'size.create', NULL, NULL, CAST(N'2025-01-26T09:56:02.097' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (3, N'CT_Size', N'{"name":"J","status":1,"createdAt":"2025-01-01"}', N'size.create', N'Cannot insert the value NULL into column ''createdAt'', table ''NTwoStyleDB.dbo.CT_Size''; column does not allow nulls. INSERT fails.', NULL, CAST(N'2025-01-26T09:56:40.987' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (4, N'CT_Size', N'{"name":"J","status":1,"createdAt":"2025-01-01"}', N'size.create', N'Cannot insert the value NULL into column ''createdAt'', table ''NTwoStyleDB.dbo.CT_Size''; column does not allow nulls. INSERT fails.', NULL, CAST(N'2025-01-26T09:57:10.110' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (5, N'CT_Size', N'{"name":"J","status":1,"createdAt":"2025-01-01"}', N'size.create', N'Cannot insert the value NULL into column ''createdAt'', table ''NTwoStyleDB.dbo.CT_Size''; column does not allow nulls. INSERT fails.', NULL, CAST(N'2025-01-26T09:58:38.870' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (6, N'CT_Size', N'{"name":"J","status":1,"createdAt":"2025-01-01"}', N'size.create', N'Incorrect syntax near '',''.', NULL, CAST(N'2025-01-26T10:17:24.850' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (7, N'CT_Size', N'{"name":"J","status":1,"createdAt":"2025-01-01"}', N'size.create', N'Cannot insert the value NULL into column ''createdAt'', table ''NTwoStyleDB.dbo.CT_Size''; column does not allow nulls. INSERT fails.', NULL, CAST(N'2025-01-26T10:18:47.597' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (8, N'CT_Size', N'{"name":"J","status":1,"createdAt":"2025-01-01"}', N'size.create', NULL, NULL, CAST(N'2025-01-26T10:20:50.047' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (9, N'CT_Size', N'{"search":null,"pagina":1}', N'size.list', N'Invalid column name ''fechaCreacion''.', NULL, CAST(N'2025-01-26T10:24:34.447' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (10, N'CT_Size', N'{"search":null,"pagina":1}', N'size.list', N'Invalid column name ''fechaCreacion''.', NULL, CAST(N'2025-01-26T10:25:44.120' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (11, N'CT_Size', N'{"search":null,"pagina":1}', N'size.list', NULL, NULL, CAST(N'2025-01-26T10:27:03.207' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (12, N'CT_Size', N'{"search":null,"pagina":1}', N'size.list', NULL, NULL, CAST(N'2025-01-26T10:27:10.150' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (13, N'CT_Size', N'{"search":null,"pagina":1}', N'size.list', NULL, NULL, CAST(N'2025-01-26T10:27:42.560' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (14, N'CT_Size', N'{"search":null,"pagina":1}', N'size.list', NULL, NULL, CAST(N'2025-01-26T10:31:07.227' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (15, N'CT_Size', N'{"id":9}', N'size.get', NULL, NULL, CAST(N'2025-01-26T10:32:15.573' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (16, N'CT_Size', N'{"id":9,"name":"X","status":0}', N'size.edit', NULL, NULL, CAST(N'2025-01-26T10:32:47.743' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1006, N'CT_ProductStatus', N'{"search":null,"pagina":1}', N'productStatus.list', NULL, NULL, CAST(N'2025-01-26T11:59:48.973' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1007, N'CT_ProductStatus', N'{"name":"Obsoleto","status":1}', N'productStatus.create', NULL, NULL, CAST(N'2025-01-26T12:00:02.117' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1008, N'CT_Size', N'{"search":null,"pagina":1}', N'size.list', NULL, NULL, CAST(N'2025-01-26T14:02:19.800' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1009, N'CT_Size', N'{"search":null,"pagina":1}', N'size.list', NULL, NULL, CAST(N'2025-01-26T14:18:56.403' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1010, N'CT_Size', N'{"id":16}', N'size.get', NULL, NULL, CAST(N'2025-01-26T14:19:12.300' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1011, N'CT_Size', N'{"id":16,"name":"g","status":1}', N'size.edit', NULL, NULL, CAST(N'2025-01-26T14:19:26.490' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1012, N'CT_Size', N'{"id":16}', N'size.get', NULL, NULL, CAST(N'2025-01-26T14:19:33.223' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1013, N'CT_Brand', N'{"search":null,"pagina":1}', N'brand.list', NULL, NULL, CAST(N'2025-01-26T14:36:14.783' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1014, N'CT_Rol', N'{"name":"Contador General","status":1}', N'rol.create', NULL, NULL, CAST(N'2025-01-26T14:46:24.630' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1015, N'CT_Rol', N'{"search":null,"pagina":1}', N'rol.list', NULL, NULL, CAST(N'2025-01-26T14:46:35.280' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1016, N'CT_Rol', N'{"id":4}', N'rol.delete', NULL, NULL, CAST(N'2025-01-26T14:46:51.073' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1017, N'CT_Rol', N'{"name":"Contador General","status":1}', N'rol.create', NULL, NULL, CAST(N'2025-01-26T14:47:02.157' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1018, N'CT_Rol', N'{"id":5,"name":"Contador General","status":0}', N'rol.edit', NULL, NULL, CAST(N'2025-01-26T14:47:20.487' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1019, N'CT_Rol', N'{"id":5}', N'rol.get', NULL, NULL, CAST(N'2025-01-26T14:47:38.850' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1020, N'CT_Size', N'{"search":null,"pagina":1}', N'size.list', NULL, NULL, CAST(N'2025-01-26T15:44:26.367' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1021, N'InicioSesion', N'{"username":"admin","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:23:11.637' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1022, N'InicioSesion', N'{"username":"admin","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:24:58.470' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1023, N'InicioSesion', N'{"username":"admin","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:27:05.490' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1024, N'InicioSesion', N'{"user":"admin","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:31:30.360' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1025, N'InicioSesion', N'{"user":"admin","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:33:44.810' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1026, N'InicioSesion', N'{"user":"admin","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:36:31.610' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1027, N'InicioSesion', N'{"user":"admin","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:38:21.713' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1028, N'InicioSesion', N'{"user":"admin","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:40:53.740' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1029, N'InicioSesion', N'{"user":"regis","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:47:47.010' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1030, N'InicioSesion', N'{"user":"regis","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:48:32.940' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1031, N'InicioSesion', N'{"user":"regis","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:49:08.370' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1032, N'InicioSesion', N'{"user":"regis","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:53:01.557' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1033, N'InicioSesion', N'{"user":"regis","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:58:02.057' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1034, N'InicioSesion', N'{"user":"regis","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T19:59:25.580' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1035, N'InicioSesion', N'{"user":"regis","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T20:04:34.443' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1036, N'InicioSesion', N'{"user":"maria","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T20:06:40.923' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1037, N'InicioSesion', N'{"user":"maria","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T20:08:55.147' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1038, N'InicioSesion', N'{"user":"jorge","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T20:14:06.753' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1039, N'InicioSesion', N'{"user":"jorge","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T20:15:28.320' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1040, N'InicioSesion', N'{"user":"jorge","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T20:16:11.643' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1041, N'InicioSesion', N'{"user":"jorge","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T20:16:26.557' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1042, N'InicioSesion', N'{"user":"jorge","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T20:19:41.893' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1043, N'InicioSesion', N'{"user":"jorge","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T20:20:22.723' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1044, N'InicioSesion', N'{"user":"jorge","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T20:24:15.390' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1045, N'InicioSesion', N'{"user":"jorge","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T20:26:27.580' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1046, N'InicioSesion', N'{"user":"regis.valdivieso","password":"1234"}', NULL, NULL, NULL, CAST(N'2025-01-27T21:45:04.767' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1047, N'InicioSesion', N'{"user":"regis.valdivieso","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T21:45:39.460' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1048, N'InicioSesion', N'{"user":"regis.valdivieso","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-27T21:51:15.880' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1049, N'CT_Brand', N'{"search":null,"pagina":1}', N'brand.list', NULL, NULL, CAST(N'2025-01-27T21:51:32.040' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1050, N'CT_Brand', N'{"search":null,"pagina":1}', N'brand.list', NULL, NULL, CAST(N'2025-01-29T21:13:58.373' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1051, N'InicioSesion', N'{"user":"regisvaldivieso","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-29T21:15:20.953' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1052, N'InicioSesion', N'{"user":"regis.valdivieso","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-01-29T21:15:31.943' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1053, N'SP_user', N'{"user":"maria.melara","password":"password123","status":1,"name":"Maria de los Angeles","surname":"Melara Mancia","address":"Urbanizacion jardines de la sabana 2 sda 11 pol 8a casa 31","phone":"73343425","dui":"060981800","email":"regisvaldivieso16@gmail.com","rol_id":1}', N'user.create', NULL, NULL, CAST(N'2025-01-30T20:12:21.843' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1054, N'SP_user', N'{"user":"maria.melara","password":"password123","status":1,"name":"Maria de los Angeles","surname":"Melara Mancia","address":"Urbanizacion jardines de la sabana 2 sda 11 pol 8a casa 31","phone":"73343425","dui":"060981809","email":"regisvaldivieso16@gmail.com","rol_id":1}', N'user.create', NULL, NULL, CAST(N'2025-01-30T20:12:40.173' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1055, N'SP_user', N'{"rol_id":null,"search":null,"pagina":1}', N'user.list', N'Incorrect syntax near the keyword ''user''.', NULL, CAST(N'2025-01-30T20:14:42.673' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1056, N'SP_user', N'{"rol_id":null,"search":null,"pagina":1}', N'user.list', NULL, NULL, CAST(N'2025-01-30T20:16:50.347' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1057, N'SP_user', N'{"id":1}', N'user.get', NULL, NULL, CAST(N'2025-01-30T20:17:35.547' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1058, N'SP_user', N'{"id":11}', N'user.get', NULL, NULL, CAST(N'2025-01-30T20:17:44.203' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1059, N'SP_user', N'{"id":1}', N'user.delete', NULL, NULL, CAST(N'2025-01-30T20:18:05.123' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1060, N'SP_user', N'{"id":11}', N'user.get', NULL, NULL, CAST(N'2025-01-30T20:18:13.853' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1061, N'SP_user', N'{"id":11}', N'user.delete', NULL, NULL, CAST(N'2025-01-30T20:19:13.470' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1062, N'SP_user', N'{"id":11}', N'user.get', NULL, NULL, CAST(N'2025-01-30T20:19:18.807' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1063, N'SP_user', N'{"id":11,"user":"string","password":"string","status":1,"name":"Regis Steve","surname":"Valdivieso Menjivar","address":"string","phone":"string","dui":"string","email":"string","rol_id":0}', N'user.edit', N'The UPDATE statement conflicted with the FOREIGN KEY constraint "FK_CT_User_CT_Rol_rol_id". The conflict occurred in database "NTwoStyleDB", table "dbo.CT_Rol", column ''id''.', NULL, CAST(N'2025-01-30T20:25:24.657' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1064, N'SP_user', N'{"id":11,"user":"string","password":"string","status":1,"name":"Regis Steve","surname":"Valdivieso Menjivar","address":"string","phone":"string","dui":"string","email":"string","rol_id":2}', N'user.edit', NULL, NULL, CAST(N'2025-01-30T20:25:45.890' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1065, N'SP_Product', N'{"sku":"CAM-ALG-BLUE","name":"Camiseta deportiva","description":"Camisa de color azul para hacer deporte","path":"uploads/products/07e1ac9d-d930-4125-8e54-32ae8b26db9c_prueba.jpg","image_path":null,"productStatus_id":1,"productType_id":2,"productMaterial_id":3,"brand_id":1,"color_id":2,"size_id":10}', N'product.create', N'The INSERT statement conflicted with the FOREIGN KEY constraint "FK_Products_CT_ProductType_productStatus_id". The conflict occurred in database "NTwoStyleDB", table "dbo.CT_ProductType", column ''id''.', NULL, CAST(N'2025-02-01T20:59:09.680' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1066, N'SP_Product', N'{"sku":"CAM-ALG-BLUE","name":"Camiseta deportiva","description":"Camisa de color azul para hacer deporte","path":"uploads/products/f6cab14d-508e-41fb-8976-a0f892f4a977_prueba.jpg","image_path":null,"productStatus_id":1,"productType_id":2,"productMaterial_id":3,"brand_id":1,"color_id":2,"size_id":10}', N'product.create', NULL, NULL, CAST(N'2025-02-01T21:02:45.027' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1067, N'SP_Product', N'{"search":null,"pagina":1}', N'product.list', N'Must declare the scalar variable "@id".', NULL, CAST(N'2025-02-01T21:04:56.253' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1068, N'SP_Product', N'{"search":null,"pagina":1}', N'product.list', N'Incorrect syntax near the keyword ''as''.', NULL, CAST(N'2025-02-01T21:05:41.043' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1069, N'SP_Product', N'{"search":null,"pagina":1}', N'product.list', NULL, NULL, CAST(N'2025-02-01T21:11:04.200' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1070, N'SP_Product', N'{"search":null,"pagina":1}', N'product.list', NULL, NULL, CAST(N'2025-02-01T21:12:50.973' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1071, N'SP_Product', N'{"id":1}', N'product.get', NULL, NULL, CAST(N'2025-02-01T21:13:00.860' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1072, N'SP_Product', N'{"id":2}', N'product.get', NULL, NULL, CAST(N'2025-02-01T21:13:07.353' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1073, N'SP_Product', N'{"id":1}', N'product.delete', NULL, NULL, CAST(N'2025-02-01T21:14:36.687' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1074, N'SP_Product', N'{"sku":"CAM-ALG-BLUE","name":"Camiseta deportiva","description":"Camisa de color azul para hacer deporte","path":"uploads/products/9e2613c5-5bfd-4f4b-bf00-1411355eb815_prueba.jpg","image_path":null,"productStatus_id":1,"productType_id":2,"productMaterial_id":3,"brand_id":1,"color_id":2,"size_id":10}', N'product.create', NULL, NULL, CAST(N'2025-02-01T21:14:48.203' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1075, N'SP_Product', N'{"search":null,"pagina":1}', N'product.list', NULL, NULL, CAST(N'2025-02-01T21:14:59.820' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1076, N'SP_Product', N'{"id":2,"sku":"CAM-ALG-BLACK","name":"Camiseta polo","description":"Camisa de color azul para hacer deporte y nadar","path":null,"image_path":{"ContentDisposition":"form-data; name=\"image_path\"; filename=\"m15mmjdypbp71.jpg\"","ContentType":"image/jpeg","Headers":{"Content-Disposition":["form-data; name=\"image_path\"; filename=\"m15mmjdypbp71.jpg\""],"Content-Type":["image/jpeg"]},"Length":443471,"Name":"image_path","FileName":"m15mmjdypbp71.jpg"},"productStatus_id":2,"productType_id":3,"productMaterial_id":2,"brand_id":2,"color_id":3,"size_id":11}', N'product.edit', NULL, NULL, CAST(N'2025-02-01T21:20:02.850' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1077, N'SP_Product', N'{"id":2,"sku":"CAM-ALG-BLACK","name":"Camiseta polo","description":"Camisa de color azul para hacer deporte y nadar","path":null,"image_path":{"ContentDisposition":"form-data; name=\"image_path\"; filename=\"m15mmjdypbp71.jpg\"","ContentType":"image/jpeg","Headers":{"Content-Disposition":["form-data; name=\"image_path\"; filename=\"m15mmjdypbp71.jpg\""],"Content-Type":["image/jpeg"]},"Length":443471,"Name":"image_path","FileName":"m15mmjdypbp71.jpg"},"productStatus_id":2,"productType_id":3,"productMaterial_id":2,"brand_id":2,"color_id":3,"size_id":11}', N'product.edit', NULL, NULL, CAST(N'2025-02-01T21:23:00.383' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1078, N'SP_Product', N'{"id":2,"sku":"CAM-ALG-BLACK","name":"Camiseta polo","description":"Camisa de color azul para hacer deporte y nadar","path":null,"image_path":{"ContentDisposition":"form-data; name=\"image_path\"; filename=\"m15mmjdypbp71.jpg\"","ContentType":"image/jpeg","Headers":{"Content-Disposition":["form-data; name=\"image_path\"; filename=\"m15mmjdypbp71.jpg\""],"Content-Type":["image/jpeg"]},"Length":443471,"Name":"image_path","FileName":"m15mmjdypbp71.jpg"},"productStatus_id":2,"productType_id":3,"productMaterial_id":2,"brand_id":2,"color_id":3,"size_id":11}', N'product.edit', NULL, NULL, CAST(N'2025-02-01T21:24:03.563' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1079, N'SP_Product', N'{"id":2,"sku":"CAM-ALG-BLACK","name":"Camiseta polo","description":"Camisa de color azul para hacer deporte y nadar","path":null,"image_path":{"ContentDisposition":"form-data; name=\"image_path\"; filename=\"m15mmjdypbp71.jpg\"","ContentType":"image/jpeg","Headers":{"Content-Disposition":["form-data; name=\"image_path\"; filename=\"m15mmjdypbp71.jpg\""],"Content-Type":["image/jpeg"]},"Length":443471,"Name":"image_path","FileName":"m15mmjdypbp71.jpg"},"productStatus_id":2,"productType_id":3,"productMaterial_id":2,"brand_id":2,"color_id":3,"size_id":11}', N'product.edit', NULL, NULL, CAST(N'2025-02-01T21:25:04.790' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1080, N'SP_Product', N'{"id":2,"sku":"CAM-ALG-RED","name":"Camiseta ROJA","description":"Camisa de color azul para hacer deporte y nadar","path":null,"image_path":{"ContentDisposition":"form-data; name=\"image_path\"; filename=\"prueba.jpg\"","ContentType":"image/jpeg","Headers":{"Content-Disposition":["form-data; name=\"image_path\"; filename=\"prueba.jpg\""],"Content-Type":["image/jpeg"]},"Length":260854,"Name":"image_path","FileName":"prueba.jpg"},"productStatus_id":2,"productType_id":3,"productMaterial_id":2,"brand_id":2,"color_id":3,"size_id":11}', N'product.edit', NULL, NULL, CAST(N'2025-02-01T21:25:46.923' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1081, N'SP_Product', N'{"id":2,"sku":"CAM-ALG-GRAY","name":"Camiseta ROJA","description":"Camisa de color azul para hacer deporte y nadar","path":null,"image_path":{"ContentDisposition":"form-data; name=\"image_path\"; filename=\"prueba.jpg\"","ContentType":"image/jpeg","Headers":{"Content-Disposition":["form-data; name=\"image_path\"; filename=\"prueba.jpg\""],"Content-Type":["image/jpeg"]},"Length":260854,"Name":"image_path","FileName":"prueba.jpg"},"productStatus_id":2,"productType_id":3,"productMaterial_id":2,"brand_id":2,"color_id":3,"size_id":11}', N'product.edit', NULL, NULL, CAST(N'2025-02-01T21:26:24.937' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1082, N'SP_Catalogo', N'{"name":"Pierre cardan","status":1}', N'brand.create', N'JSON text is not properly formatted. Unexpected character ''F'' is found at position 0.', 10, CAST(N'2025-02-03T20:32:17.350' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1083, N'SP_Catalogo', N'{"name":"Pierre cardan","status":1}', N'brand.create', N'JSON text is not properly formatted. Unexpected character ''F'' is found at position 0.', 10, CAST(N'2025-02-03T20:35:40.280' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1084, N'SP_Role', N'{"search":null,"pagina":1}', N'rol.list', NULL, 10, CAST(N'2025-02-03T20:47:27.340' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1085, N'Role', N'{"search":null,"pagina":1}', N'rol.list', NULL, NULL, CAST(N'2025-02-03T20:47:27.367' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1086, N'SP_Role', N'{"id":5}', N'rol.delete', NULL, 10, CAST(N'2025-02-03T20:48:18.560' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1087, N'InicioSesion', N'{"user":"regis.valdivieso","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-02-04T20:37:57.810' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1088, N'InicioSesion', N'{"user":"regis.valdivieso","password":"password123"}', NULL, NULL, NULL, CAST(N'2025-02-04T20:59:56.237' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1089, N'SP_ProductPrice', N'{"product_id":2,"clientType_id":1,"price":6.0}', N'productprice.create', NULL, 10, CAST(N'2025-02-04T21:04:28.577' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1090, N'SP_ProductPrice', N'{"product_id":2,"clientType_id":1,"price":6.0}', N'productprice.create', NULL, 10, CAST(N'2025-02-04T21:10:05.280' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1091, N'SP_ProductPrice', N'{"product_id":2,"clientType_id":1,"price":6.0}', N'productprice.create', NULL, NULL, CAST(N'2025-02-04T21:10:05.307' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1092, N'SP_ProductPrice', N'{"search":null,"pagina":1}', N'productprice.list', NULL, 10, CAST(N'2025-02-04T21:10:27.057' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1093, N'SP_ProductPrice', N'{"search":null,"pagina":1}', N'productprice.list', N'The column ''name'' was specified multiple times for ''dt''.', NULL, CAST(N'2025-02-04T21:10:27.113' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1094, N'SP_ProductPrice', N'{"search":null,"pagina":1}', N'productprice.list', NULL, 10, CAST(N'2025-02-04T21:12:42.307' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1095, N'SP_ProductPrice', N'{"search":null,"pagina":1}', N'productprice.list', NULL, NULL, CAST(N'2025-02-04T21:12:42.320' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1096, N'SP_ProductPrice', N'{"product_id":2,"clientType_id":2,"price":15.0}', N'productprice.create', NULL, 10, CAST(N'2025-02-04T21:12:59.807' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1097, N'SP_ProductPrice', N'{"product_id":2,"clientType_id":2,"price":15.0}', N'productprice.create', NULL, NULL, CAST(N'2025-02-04T21:12:59.820' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1098, N'SP_ProductPrice', N'{"search":null,"pagina":1}', N'productprice.list', NULL, 10, CAST(N'2025-02-04T21:13:07.920' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1099, N'SP_ProductPrice', N'{"search":null,"pagina":1}', N'productprice.list', NULL, NULL, CAST(N'2025-02-04T21:13:07.963' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1100, N'SP_ProductPrice', N'{"id":1,"product_id":2,"clientType_id":1,"price":5.0}', N'productprice.edit', NULL, 10, CAST(N'2025-02-04T21:14:33.537' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1101, N'SP_ProductPrice', N'{"id":1,"product_id":2,"clientType_id":1,"price":5.0}', N'productprice.edit', NULL, 10, CAST(N'2025-02-04T21:15:11.420' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1102, N'SP_ProductPrice', N'{"id":1,"product_id":2,"clientType_id":1,"price":5.0}', N'productprice.edit', NULL, NULL, CAST(N'2025-02-04T21:15:11.460' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1103, N'SP_ProductPrice', N'{"id":1,"product_id":2,"clientType_id":1,"price":5.0}', N'productprice.edit', NULL, 10, CAST(N'2025-02-04T21:15:41.830' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1104, N'SP_ProductPrice', N'{"id":1,"product_id":2,"clientType_id":1,"price":5.0}', N'productprice.edit', NULL, NULL, CAST(N'2025-02-04T21:15:41.870' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1105, N'SP_ProductPrice', N'{"search":null,"pagina":1}', N'productprice.list', NULL, 10, CAST(N'2025-02-04T21:15:46.607' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1106, N'SP_ProductPrice', N'{"search":null,"pagina":1}', N'productprice.list', NULL, NULL, CAST(N'2025-02-04T21:15:46.623' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1107, N'SP_ProductPrice', N'{"id":2}', N'productprice.get', NULL, 10, CAST(N'2025-02-04T21:16:07.157' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1108, N'SP_ProductPrice', N'{"id":2}', N'productprice.get', NULL, NULL, CAST(N'2025-02-04T21:16:07.170' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1109, N'SP_ProductPrice', N'{"id":2}', N'productprice.delete', NULL, 10, CAST(N'2025-02-04T21:16:23.180' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1110, N'SP_ProductPrice', N'{"id":2}', N'productprice.delete', NULL, NULL, CAST(N'2025-02-04T21:16:23.180' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1111, N'SP_ProductPrice', N'{"search":null,"pagina":1}', N'productprice.list', NULL, 10, CAST(N'2025-02-04T21:16:28.130' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1112, N'SP_ProductPrice', N'{"search":null,"pagina":1}', N'productprice.list', NULL, NULL, CAST(N'2025-02-04T21:16:28.133' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1113, N'SP_InventoryMovement', N'{"product_id":1,"movementType":1,"quantity":100,"observation":"primer ingreso camisas nike","sale_id":null,"user_id":1}', N'inventorymovement.create', NULL, 10, CAST(N'2025-02-08T09:09:38.713' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1114, N'SP_InventoryMovement', N'{"product_id":1,"movementType":1,"quantity":100,"observation":"primer ingreso camisas nike","sale_id":null,"user_id":1}', N'inventorymovement.create', NULL, 10, CAST(N'2025-02-08T09:10:53.603' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1115, N'SP_InventoryMovement', N'{"product_id":1,"movementType":1,"quantity":100,"observation":"primer ingreso camisas nike","sale_id":null,"user_id":1}', N'inventorymovement.create', NULL, 10, CAST(N'2025-02-08T09:11:32.123' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1116, N'SP_InventoryMovement', N'{"product_id":1,"movementType":1,"quantity":100,"observation":"primer ingreso camisas nike","sale_id":null,"user_id":1}', N'inventorymovement.create', N'Cannot insert the value NULL into column ''productStatus_id'', table ''NTwoStyleDB.dbo.InventoryMovement''; column does not allow nulls. INSERT fails.', NULL, CAST(N'2025-02-08T09:11:33.057' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1117, N'SP_InventoryMovement', N'{"product_id":1,"movementType":1,"productStatus_id":0,"quantity":100,"observation":"primer ingreso camisas nike","sale_id":null,"user_id":1}', N'inventorymovement.create', NULL, 10, CAST(N'2025-02-08T09:15:39.277' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1118, N'SP_InventoryMovement', N'{"product_id":1,"movementType":1,"productStatus_id":0,"quantity":100,"observation":"primer ingreso camisas nike","sale_id":null,"user_id":1}', N'inventorymovement.create', N'The INSERT statement conflicted with the FOREIGN KEY constraint "FK_InventoryMovement_Product_product_id". The conflict occurred in database "NTwoStyleDB", table "dbo.Product", column ''id''.', NULL, CAST(N'2025-02-08T09:15:39.307' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1119, N'SP_InventoryMovement', N'{"product_id":2,"movementType":1,"productStatus_id":0,"quantity":100,"observation":"primer ingreso camisas nike","sale_id":null,"user_id":1}', N'inventorymovement.create', NULL, 10, CAST(N'2025-02-08T09:16:03.097' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1120, N'SP_InventoryMovement', N'{"product_id":2,"movementType":1,"productStatus_id":0,"quantity":100,"observation":"primer ingreso camisas nike","sale_id":null,"user_id":1}', N'inventorymovement.create', N'The INSERT statement conflicted with the FOREIGN KEY constraint "FK_InventoryMovement_CT_ProductStatus_productStatus_id". The conflict occurred in database "NTwoStyleDB", table "dbo.CT_ProductStatus", column ''id''.', NULL, CAST(N'2025-02-08T09:16:03.887' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1121, N'SP_InventoryMovement', N'{"product_id":2,"movementType":1,"productStatus_id":1,"quantity":100,"observation":"primer ingreso camisas nike","sale_id":null,"user_id":1}', N'inventorymovement.create', NULL, 10, CAST(N'2025-02-08T09:16:34.313' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1122, N'SP_InventoryMovement', N'{"product_id":2,"movementType":1,"productStatus_id":1,"quantity":100,"observation":"primer ingreso camisas nike","sale_id":null,"user_id":1}', N'inventorymovement.create', NULL, NULL, CAST(N'2025-02-08T09:16:34.337' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1123, N'SP_InventoryMovement', N'{"productStatus_id":2,"observation":"4 productos estaban malos","quantity":96,"user_id":1,"id":4}', N'inventorymovement.edit', NULL, 10, CAST(N'2025-02-08T09:22:44.533' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1124, N'SP_InventoryMovement', N'{"productStatus_id":2,"observation":"4 productos estaban malos","quantity":96,"user_id":1,"id":4}', N'inventorymovement.edit', NULL, NULL, CAST(N'2025-02-08T09:22:44.580' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1125, N'SP_InventoryMovement', N'{"search":null,"pagina":1}', N'inventorymovement.list', NULL, 10, CAST(N'2025-02-08T09:41:55.717' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1126, N'SP_InventoryMovement', N'{"search":null,"pagina":1}', N'inventorymovement.list', N'Invalid column name ''createdAt''.', NULL, CAST(N'2025-02-08T09:41:55.760' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1127, N'SP_InventoryMovement', N'{"search":null,"pagina":1}', N'inventorymovement.list', NULL, 10, CAST(N'2025-02-08T09:42:32.123' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1128, N'SP_InventoryMovement', N'{"search":null,"pagina":1}', N'inventorymovement.list', NULL, NULL, CAST(N'2025-02-08T09:42:32.147' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1129, N'SP_InventoryMovement', N'{"id":4}', N'inventorymovement.get', NULL, 10, CAST(N'2025-02-08T09:43:18.563' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1130, N'SP_InventoryMovement', N'{"id":4}', N'inventorymovement.get', NULL, NULL, CAST(N'2025-02-08T09:43:18.587' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1131, N'SP_InventoryMovement', N'{"id":5}', N'inventorymovement.get', NULL, 10, CAST(N'2025-02-08T09:43:29.163' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1132, N'SP_InventoryMovement', N'{"id":5}', N'inventorymovement.get', NULL, NULL, CAST(N'2025-02-08T09:43:29.167' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1133, N'SP_InventoryMovement', N'{"id":4}', N'inventorymovement.delete', NULL, 10, CAST(N'2025-02-08T09:43:43.647' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1134, N'SP_InventoryMovement', N'{"id":4}', N'inventorymovement.delete', NULL, NULL, CAST(N'2025-02-08T09:43:43.650' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1135, N'SP_InventoryMovement', N'{"id":4}', N'inventorymovement.delete', NULL, 10, CAST(N'2025-02-08T09:43:48.130' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1136, N'SP_InventoryMovement', N'{"id":4}', N'inventorymovement.delete', NULL, NULL, CAST(N'2025-02-08T09:43:48.157' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1137, N'SP_Catalogo', N'{"search":"testo para busqueda","pagina":1}', N'brand.list', N'Procedure or function ''SP_Catalogo'' expects parameter ''@table'', which was not supplied.', 10, CAST(N'2025-02-10T23:14:35.403' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1138, N'SP_Catalogo', N'{"search":null,"pagina":1}', N'brand.list', N'Procedure or function ''SP_Catalogo'' expects parameter ''@table'', which was not supplied.', 10, CAST(N'2025-02-10T23:14:42.007' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1139, N'SP_Catalogo', N'{"search":null,"pagina":1}', N'brand.list', N'Procedure or function ''SP_Catalogo'' expects parameter ''@table'', which was not supplied.', 10, CAST(N'2025-02-10T23:16:35.713' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1140, N'SP_Catalogo', N'{"search":null,"pagina":1}', N'brand.list', N'Procedure or function ''SP_Catalogo'' expects parameter ''@table'', which was not supplied.', 10, CAST(N'2025-02-10T23:18:25.350' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1141, N'SP_Catalogo', N'{"search":null,"pagina":1}', N'brand.list', NULL, 10, CAST(N'2025-02-10T23:19:31.607' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1142, N'CT_Brand', N'{"search":null,"pagina":1}', N'brand.list', NULL, NULL, CAST(N'2025-02-10T23:19:31.657' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1143, N'SP_Catalogo', N'{"search":"testo para busqueda","pagina":1}', N'brand.list', NULL, 10, CAST(N'2025-02-10T23:19:52.050' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1144, N'CT_Brand', N'{"search":"testo para busqueda","pagina":1}', N'brand.list', NULL, NULL, CAST(N'2025-02-10T23:19:52.050' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1145, N'SP_Catalogo', N'{"id":1}', N'brand.get', NULL, 10, CAST(N'2025-02-10T23:21:39.530' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1146, N'SP_Catalogo', N'{"id":2}', N'brand.delete', NULL, 10, CAST(N'2025-02-10T23:22:19.263' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1147, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":100,"price":5.00}]}', N'sale.create', NULL, 10, CAST(N'2025-02-14T19:34:57.547' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1148, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":100,"price":5.00}]}', N'sale.create', N'Procedure or function SP_Sale has too many arguments specified.', 10, CAST(N'2025-02-14T19:37:36.330' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1149, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":100,"price":5.00}]}', N'sale.create', N'Procedure or function SP_Sale has too many arguments specified.', 10, CAST(N'2025-02-14T19:39:08.253' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1150, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":100,"price":5.00}]}', N'sale.create', N'Procedure or function SP_Sale has too many arguments specified.', 10, CAST(N'2025-02-14T19:40:09.247' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1151, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":100,"price":5.00}]}', N'sale.create', N'Procedure or function SP_Sale has too many arguments specified.', 10, CAST(N'2025-02-14T19:42:27.870' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1152, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":100,"price":5.00}]}', N'sale.create', N'Procedure or function SP_Sale has too many arguments specified.', 10, CAST(N'2025-02-14T19:43:05.737' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1153, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":100,"price":5.00}]}', N'sale.create', NULL, 10, CAST(N'2025-02-14T19:47:30.687' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1154, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":100,"price":5.00}]}', N'sale.create', NULL, NULL, CAST(N'2025-02-14T19:47:30.767' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1155, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":10,"price":5.00}]}', N'sale.create', NULL, 10, CAST(N'2025-02-14T19:47:43.500' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1156, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":10,"price":5.00}]}', N'sale.create', NULL, NULL, CAST(N'2025-02-14T19:47:43.537' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1157, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":20,"price":5.00}]}', N'sale.create', NULL, 10, CAST(N'2025-02-14T19:48:30.687' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1158, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":20,"price":5.00}]}', N'sale.create', NULL, NULL, CAST(N'2025-02-14T19:48:30.720' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1159, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":20,"price":5.00}]}', N'sale.create', NULL, NULL, CAST(N'2025-02-14T19:49:58.210' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1160, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":20,"price":5.00}]}', N'sale.create', NULL, NULL, CAST(N'2025-02-14T19:50:09.313' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1161, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":20,"price":5.00}]}', N'sale.create', N'Cannot insert the value NULL into column ''product_id'', table ''NTwoStyleDB.dbo.SaleDetail''; column does not allow nulls. INSERT fails.', NULL, CAST(N'2025-02-14T19:55:57.857' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1162, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":20,"price":5.00}]}', N'sale.create', N'Cannot insert the value NULL into column ''productStatus_id'', table ''NTwoStyleDB.dbo.InventoryMovement''; column does not allow nulls. INSERT fails.', NULL, CAST(N'2025-02-14T19:58:30.940' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1163, N'SP_Sale', N'{"client_id":1,"total":500.0,"products":[{"product_id":2,"quantity":20,"price":5.00}]}', N'sale.create', NULL, NULL, CAST(N'2025-02-14T20:02:14.500' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1164, N'SP_Product', N'{"sku":"10602020","name":"Zapatos","description":"Zapatos samoa","path":"uploads/products/3b19c6ff-e2ba-495d-9538-8693170c5916_unnamed.jpg","image_path":null,"productType_id":4,"productMaterial_id":3,"brand_id":2,"color_id":3,"size_id":11}', N'product.create', NULL, 10, CAST(N'2025-02-14T20:10:29.627' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1165, N'SP_Product', N'{"sku":"10602020","name":"Zapatos","description":"Zapatos samoa","path":"uploads/products/6094122d-166c-494f-8197-302bfa156466_unnamed.jpg","image_path":null,"productType_id":4,"productMaterial_id":3,"brand_id":2,"color_id":3,"size_id":11}', N'product.create', NULL, 10, CAST(N'2025-02-14T20:12:51.940' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1166, N'SP_Product', N'{"sku":"10602020","name":"Zapatos","description":"Zapatos samoa","path":"uploads/products/6094122d-166c-494f-8197-302bfa156466_unnamed.jpg","image_path":null,"productType_id":4,"productMaterial_id":3,"brand_id":2,"color_id":3,"size_id":11}', N'product.create', N'Cannot insert the value NULL into column ''productStatus_id'', table ''NTwoStyleDB.dbo.Product''; column does not allow nulls. INSERT fails.', NULL, CAST(N'2025-02-14T20:12:51.977' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1167, N'SP_Product', N'{"sku":"10602020","name":"Zapatos","description":"Zapatos samoa","path":"uploads/products/c8216d4c-c14e-4d6d-b242-53fcfeca737a_unnamed.jpg","image_path":null,"productType_id":4,"productMaterial_id":3,"brand_id":2,"color_id":3,"size_id":11}', N'product.create', NULL, 10, CAST(N'2025-02-14T20:14:18.933' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1168, N'SP_Product', N'{"sku":"10602020","name":"Zapatos","description":"Zapatos samoa","path":"uploads/products/c8216d4c-c14e-4d6d-b242-53fcfeca737a_unnamed.jpg","image_path":null,"productType_id":4,"productMaterial_id":3,"brand_id":2,"color_id":3,"size_id":11}', N'product.create', NULL, NULL, CAST(N'2025-02-14T20:14:18.960' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1169, N'SP_Product', N'{"id":4,"sku":"10602020","name":"Zapatos","description":"Zapatos samoa","path":null,"image_path":{"ContentDisposition":"form-data; name=\"image_path\"; filename=\"images (1).jpg\"","ContentType":"image/jpeg","Headers":{"Content-Disposition":["form-data; name=\"image_path\"; filename=\"images (1).jpg\""],"Content-Type":["image/jpeg"]},"Length":4688,"Name":"image_path","FileName":"images (1).jpg"},"productType_id":4,"productMaterial_id":3,"brand_id":2,"color_id":1,"size_id":12}', N'product.edit', NULL, 10, CAST(N'2025-02-14T20:17:23.637' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1170, N'SP_Product', N'{"id":4,"sku":"10602020","name":"Zapatos","description":"Zapatos samoa","path":null,"image_path":{"ContentDisposition":"form-data; name=\"image_path\"; filename=\"images (1).jpg\"","ContentType":"image/jpeg","Headers":{"Content-Disposition":["form-data; name=\"image_path\"; filename=\"images (1).jpg\""],"Content-Type":["image/jpeg"]},"Length":4688,"Name":"image_path","FileName":"images (1).jpg"},"productType_id":4,"productMaterial_id":3,"brand_id":2,"color_id":1,"size_id":12}', N'product.edit', N'The UPDATE statement conflicted with the FOREIGN KEY constraint "FK_Products_CT_Size_size_id". The conflict occurred in database "NTwoStyleDB", table "dbo.CT_Size", column ''id''.', NULL, CAST(N'2025-02-14T20:17:24.260' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1171, N'SP_Product', N'{"id":4,"sku":"10602020","name":"Zapatos","description":"Zapatos samoa","path":null,"image_path":{"ContentDisposition":"form-data; name=\"image_path\"; filename=\"images (1).jpg\"","ContentType":"image/jpeg","Headers":{"Content-Disposition":["form-data; name=\"image_path\"; filename=\"images (1).jpg\""],"Content-Type":["image/jpeg"]},"Length":4688,"Name":"image_path","FileName":"images (1).jpg"},"productType_id":4,"productMaterial_id":3,"brand_id":2,"color_id":1,"size_id":16}', N'product.edit', NULL, 10, CAST(N'2025-02-14T20:17:51.727' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1172, N'SP_Product', N'{"id":4,"sku":"10602020","name":"Zapatos","description":"Zapatos samoa","path":null,"image_path":{"ContentDisposition":"form-data; name=\"image_path\"; filename=\"images (1).jpg\"","ContentType":"image/jpeg","Headers":{"Content-Disposition":["form-data; name=\"image_path\"; filename=\"images (1).jpg\""],"Content-Type":["image/jpeg"]},"Length":4688,"Name":"image_path","FileName":"images (1).jpg"},"productType_id":4,"productMaterial_id":3,"brand_id":2,"color_id":1,"size_id":16}', N'product.edit', NULL, NULL, CAST(N'2025-02-14T20:17:52.053' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1173, N'SP_Product', N'{"search":null,"pagina":1}', N'product.list', NULL, 10, CAST(N'2025-02-14T20:18:40.487' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1174, N'SP_Product', N'{"search":null,"pagina":1}', N'product.list', NULL, NULL, CAST(N'2025-02-14T20:18:40.510' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1175, N'SP_Product', N'{"id":4}', N'product.get', NULL, 10, CAST(N'2025-02-14T20:19:13.647' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1176, N'SP_Product', N'{"id":4}', N'product.get', NULL, NULL, CAST(N'2025-02-14T20:19:13.877' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1177, N'SP_Product', N'{"id":4}', N'product.delete', NULL, 10, CAST(N'2025-02-14T20:19:43.120' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1178, N'SP_Product', N'{"id":4}', N'product.delete', NULL, NULL, CAST(N'2025-02-14T20:19:43.143' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1179, N'SP_InventoryMovement', N'{"product_id":2,"movementType":1,"productStatus_id":4,"quantity":100,"observation":"zapatos","sale_id":0,"user_id":1}', N'inventorymovement.create', NULL, 10, CAST(N'2025-02-14T20:22:10.317' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1180, N'SP_InventoryMovement', N'{"product_id":2,"movementType":1,"productStatus_id":4,"quantity":100,"observation":"zapatos","sale_id":0,"user_id":1}', N'inventorymovement.create', NULL, NULL, CAST(N'2025-02-14T20:22:10.350' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1181, N'SP_InventoryMovement', N'{"product_id":2,"movementType":1,"productStatus_id":4,"quantity":500,"observation":"zapatos","sale_id":0,"user_id":1}', N'inventorymovement.create', NULL, 10, CAST(N'2025-02-14T20:22:58.107' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1182, N'SP_InventoryMovement', N'{"product_id":2,"movementType":1,"productStatus_id":4,"quantity":500,"observation":"zapatos","sale_id":0,"user_id":1}', N'inventorymovement.create', NULL, NULL, CAST(N'2025-02-14T20:22:58.137' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1183, N'SP_InventoryMovement', N'{"productStatus_id":4,"observation":"zapatos","quantity":500,"user_id":1,"id":7}', N'inventorymovement.edit', NULL, 10, CAST(N'2025-02-14T20:23:10.070' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1184, N'SP_InventoryMovement', N'{"productStatus_id":4,"observation":"zapatos","quantity":500,"user_id":1,"id":7}', N'inventorymovement.edit', NULL, NULL, CAST(N'2025-02-14T20:23:10.237' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1185, N'SP_InventoryMovement', N'{"search":null,"pagina":1}', N'inventorymovement.list', NULL, 10, CAST(N'2025-02-14T20:25:04.803' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1186, N'SP_InventoryMovement', N'{"search":null,"pagina":1}', N'inventorymovement.list', NULL, NULL, CAST(N'2025-02-14T20:25:04.827' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1187, N'SP_InventoryMovement', N'{"id":8}', N'inventorymovement.get', NULL, 10, CAST(N'2025-02-14T20:25:40.510' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1188, N'SP_InventoryMovement', N'{"id":8}', N'inventorymovement.get', NULL, 10, CAST(N'2025-02-14T20:26:44.730' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1189, N'SP_InventoryMovement', N'{"id":8}', N'inventorymovement.get', NULL, 10, CAST(N'2025-02-14T20:26:47.573' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1190, N'SP_InventoryMovement', N'{"id":8}', N'inventorymovement.get', NULL, 10, CAST(N'2025-02-14T20:27:01.103' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1191, N'SP_InventoryMovement', N'{"id":8}', N'inventorymovement.get', NULL, NULL, CAST(N'2025-02-14T20:27:01.427' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1192, N'SP_InventoryMovement', N'{"search":null,"pagina":1}', N'inventorymovement.list', NULL, 10, CAST(N'2025-02-14T20:29:13.813' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1193, N'SP_InventoryMovement', N'{"search":null,"pagina":1}', N'inventorymovement.list', NULL, NULL, CAST(N'2025-02-14T20:29:14.627' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1194, N'SP_InventoryMovement', N'{"id":8}', N'inventorymovement.delete', NULL, 10, CAST(N'2025-02-14T20:30:30.407' AS DateTime), NULL)
GO
INSERT [dbo].[Log] ([id], [mensaje], [contenido], [proceso], [error], [usuario_id], [fechaCreacion], [fechaActualizado]) VALUES (1195, N'SP_InventoryMovement', N'{"id":8}', N'inventorymovement.delete', NULL, NULL, CAST(N'2025-02-14T20:30:30.437' AS DateTime), NULL)
GO
SET IDENTITY_INSERT [dbo].[Log] OFF
GO
SET IDENTITY_INSERT [dbo].[Product] ON 
GO
INSERT [dbo].[Product] ([id], [sku], [name], [description], [path], [productType_id], [productMaterial_id], [brand_id], [color_id], [size_id], [createdAt], [updatedAt]) VALUES (2, N'CAM-ALG-GRAY', N'Camiseta ROJA', N'Camisa de color azul para hacer deporte y nadar', NULL, 3, 2, 2, 3, 11, CAST(N'2025-02-01T21:14:48.207' AS DateTime), CAST(N'2025-02-01T21:26:24.940' AS DateTime))
GO
SET IDENTITY_INSERT [dbo].[Product] OFF
GO
SET IDENTITY_INSERT [dbo].[ProductPrice] ON 
GO
INSERT [dbo].[ProductPrice] ([id], [product_id], [clientType_id], [price], [createdAt], [updatedAt]) VALUES (1, 2, 1, CAST(5.00 AS Decimal(10, 2)), CAST(N'2025-02-04T21:10:05.310' AS DateTime), CAST(N'2025-02-04T21:15:41.870' AS DateTime))
GO
SET IDENTITY_INSERT [dbo].[ProductPrice] OFF
GO
SET IDENTITY_INSERT [dbo].[Sale] ON 
GO
INSERT [dbo].[Sale] ([id], [client_id], [total], [createdAt]) VALUES (1, 1, CAST(500.00 AS Decimal(10, 2)), CAST(N'2025-02-14T20:02:14.500' AS DateTime))
GO
SET IDENTITY_INSERT [dbo].[Sale] OFF
GO
SET IDENTITY_INSERT [dbo].[SaleDetail] ON 
GO
INSERT [dbo].[SaleDetail] ([id], [sale_id], [product_id], [quantity], [price]) VALUES (1, 1, 2, 20, CAST(5.00 AS Decimal(10, 2)))
GO
SET IDENTITY_INSERT [dbo].[SaleDetail] OFF
GO
ALTER TABLE [dbo].[Client] ADD  DEFAULT (getdate()) FOR [createdAt]
GO
ALTER TABLE [dbo].[CT_ClientType] ADD  DEFAULT ((1)) FOR [status]
GO
ALTER TABLE [dbo].[CT_ProductMaterial] ADD  DEFAULT ((1)) FOR [status]
GO
ALTER TABLE [dbo].[CT_ProductType] ADD  DEFAULT ((1)) FOR [status]
GO
ALTER TABLE [dbo].[CT_User] ADD  DEFAULT ((1)) FOR [status]
GO
ALTER TABLE [dbo].[Log] ADD  DEFAULT (getdate()) FOR [fechaCreacion]
GO
ALTER TABLE [dbo].[BT_InventoryMovement]  WITH CHECK ADD  CONSTRAINT [FK_BT_InventoryMovement_CT_User_user_id] FOREIGN KEY([user_id])
REFERENCES [dbo].[CT_User] ([id])
GO
ALTER TABLE [dbo].[BT_InventoryMovement] CHECK CONSTRAINT [FK_BT_InventoryMovement_CT_User_user_id]
GO
ALTER TABLE [dbo].[BT_InventoryMovement]  WITH CHECK ADD  CONSTRAINT [FK_BT_InventoryMovement_InventoryMovement_inventoryMovement_id] FOREIGN KEY([inventoryMovement_id])
REFERENCES [dbo].[InventoryMovement] ([id])
GO
ALTER TABLE [dbo].[BT_InventoryMovement] CHECK CONSTRAINT [FK_BT_InventoryMovement_InventoryMovement_inventoryMovement_id]
GO
ALTER TABLE [dbo].[Client]  WITH CHECK ADD  CONSTRAINT [FK_Client_CT_ClientType_clientType_id] FOREIGN KEY([clientType_id])
REFERENCES [dbo].[CT_ClientType] ([id])
GO
ALTER TABLE [dbo].[Client] CHECK CONSTRAINT [FK_Client_CT_ClientType_clientType_id]
GO
ALTER TABLE [dbo].[CT_Module]  WITH CHECK ADD  CONSTRAINT [FK_Module_CT_Rol_rol_id] FOREIGN KEY([rol_id])
REFERENCES [dbo].[CT_Rol] ([id])
GO
ALTER TABLE [dbo].[CT_Module] CHECK CONSTRAINT [FK_Module_CT_Rol_rol_id]
GO
ALTER TABLE [dbo].[CT_User]  WITH CHECK ADD  CONSTRAINT [FK_CT_User_CT_Rol_rol_id] FOREIGN KEY([rol_id])
REFERENCES [dbo].[CT_Rol] ([id])
GO
ALTER TABLE [dbo].[CT_User] CHECK CONSTRAINT [FK_CT_User_CT_Rol_rol_id]
GO
ALTER TABLE [dbo].[InventoryMovement]  WITH CHECK ADD  CONSTRAINT [FK_InventoryMovement_CT_ProductStatus_productStatus_id] FOREIGN KEY([productStatus_id])
REFERENCES [dbo].[CT_ProductStatus] ([id])
GO
ALTER TABLE [dbo].[InventoryMovement] CHECK CONSTRAINT [FK_InventoryMovement_CT_ProductStatus_productStatus_id]
GO
ALTER TABLE [dbo].[InventoryMovement]  WITH CHECK ADD  CONSTRAINT [FK_InventoryMovement_Product_product_id] FOREIGN KEY([product_id])
REFERENCES [dbo].[Product] ([id])
GO
ALTER TABLE [dbo].[InventoryMovement] CHECK CONSTRAINT [FK_InventoryMovement_Product_product_id]
GO
ALTER TABLE [dbo].[InventoryMovement]  WITH CHECK ADD  CONSTRAINT [FK_InventoryMovement_Sale_sale_id] FOREIGN KEY([sale_id])
REFERENCES [dbo].[Sale] ([id])
GO
ALTER TABLE [dbo].[InventoryMovement] CHECK CONSTRAINT [FK_InventoryMovement_Sale_sale_id]
GO
ALTER TABLE [dbo].[Product]  WITH CHECK ADD  CONSTRAINT [FK_Products_CT_Brand_brand_id] FOREIGN KEY([brand_id])
REFERENCES [dbo].[CT_Brand] ([id])
GO
ALTER TABLE [dbo].[Product] CHECK CONSTRAINT [FK_Products_CT_Brand_brand_id]
GO
ALTER TABLE [dbo].[Product]  WITH CHECK ADD  CONSTRAINT [FK_Products_CT_Color_color_id] FOREIGN KEY([color_id])
REFERENCES [dbo].[CT_Color] ([id])
GO
ALTER TABLE [dbo].[Product] CHECK CONSTRAINT [FK_Products_CT_Color_color_id]
GO
ALTER TABLE [dbo].[Product]  WITH CHECK ADD  CONSTRAINT [FK_Products_CT_ProductMaterial_productMaterial] FOREIGN KEY([productMaterial_id])
REFERENCES [dbo].[CT_ProductMaterial] ([id])
GO
ALTER TABLE [dbo].[Product] CHECK CONSTRAINT [FK_Products_CT_ProductMaterial_productMaterial]
GO
ALTER TABLE [dbo].[Product]  WITH CHECK ADD  CONSTRAINT [FK_Products_CT_ProductType_productType_id] FOREIGN KEY([productType_id])
REFERENCES [dbo].[CT_ProductType] ([id])
GO
ALTER TABLE [dbo].[Product] CHECK CONSTRAINT [FK_Products_CT_ProductType_productType_id]
GO
ALTER TABLE [dbo].[Product]  WITH CHECK ADD  CONSTRAINT [FK_Products_CT_Size_size_id] FOREIGN KEY([size_id])
REFERENCES [dbo].[CT_Size] ([id])
GO
ALTER TABLE [dbo].[Product] CHECK CONSTRAINT [FK_Products_CT_Size_size_id]
GO
ALTER TABLE [dbo].[ProductPrice]  WITH CHECK ADD  CONSTRAINT [FK_ProductPrice_CT_ClientType_clientType_id] FOREIGN KEY([clientType_id])
REFERENCES [dbo].[CT_ClientType] ([id])
GO
ALTER TABLE [dbo].[ProductPrice] CHECK CONSTRAINT [FK_ProductPrice_CT_ClientType_clientType_id]
GO
ALTER TABLE [dbo].[ProductPrice]  WITH CHECK ADD  CONSTRAINT [FK_ProductPrice_Product_product_id] FOREIGN KEY([product_id])
REFERENCES [dbo].[Product] ([id])
GO
ALTER TABLE [dbo].[ProductPrice] CHECK CONSTRAINT [FK_ProductPrice_Product_product_id]
GO
ALTER TABLE [dbo].[Sale]  WITH CHECK ADD  CONSTRAINT [FK_Sale_Client_client_id] FOREIGN KEY([client_id])
REFERENCES [dbo].[Client] ([id])
GO
ALTER TABLE [dbo].[Sale] CHECK CONSTRAINT [FK_Sale_Client_client_id]
GO
ALTER TABLE [dbo].[SaleDetail]  WITH CHECK ADD  CONSTRAINT [FK_SaleDetail_Product_product_id] FOREIGN KEY([product_id])
REFERENCES [dbo].[Product] ([id])
GO
ALTER TABLE [dbo].[SaleDetail] CHECK CONSTRAINT [FK_SaleDetail_Product_product_id]
GO
ALTER TABLE [dbo].[SaleDetail]  WITH CHECK ADD  CONSTRAINT [FK_SaleDetail_Sale_sale_id] FOREIGN KEY([sale_id])
REFERENCES [dbo].[Sale] ([id])
GO
ALTER TABLE [dbo].[SaleDetail] CHECK CONSTRAINT [FK_SaleDetail_Sale_sale_id]
GO
/****** Object:  StoredProcedure [dbo].[SP_admin]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[SP_admin] 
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
		INSERT INTO Log (mensaje, contenido, proceso, usuario_id) 
		VALUES (@SPName, @data, @process, @user_id);
		--PRINT(@SPName)
	
		SET @idLog = SCOPE_IDENTITY();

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
					SELECT TOP 1 [value]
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
/****** Object:  StoredProcedure [dbo].[SP_Catalogo]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[SP_Catalogo]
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
            DECLARE @codigo AS VARCHAR(max) = (SELECT dbo.gPayload(@data, '$.codigo'))
            DECLARE @status AS VARCHAR(max) = (SELECT dbo.gPayload(@data, '$.status'))

            -- validation
            DECLARE @sqlVerification NVARCHAR(MAX);
            DECLARE @sqlVerificationResult NVARCHAR(MAX);
            DECLARE @params as NVARCHAR(MAX) = '@id VARCHAR(max), @sqlVerificationResult VARCHAR(max) OUTPUT'
            SET @sqlVerification = N'SELECT id FROM ' + @table + ' WITH (NOLOCK) WHERE id = @id'
            -- EXEC sp_executesql @sqlVerification, @params,  @id = @id, @sqlVerificationResult = @sqlVerificationResult OUTPUT

            DECLARE @verification AS VARCHAR(MAX) = ISNULL((@sqlVerificationResult), NULL)

            --verification code and name
            DECLARE @resultCode NVARCHAR(MAX);
            DECLARE @resultName NVARCHAR(MAX);
            DECLARE @sqlCode NVARCHAR(MAX);

            IF(@codigo IS NULL OR @codigo = '' OR @codigo = '0' OR TRY_CAST(@codigo AS int) = 0)
            BEGIN
                SET @codigo = NULL
            END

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

            IF(@codigo IS NOT NULL)
            BEGIN
                DECLARE @schema AS VARCHAR(10), @tableName AS VARCHAR(100)
                DECLARE @dataType AS VARCHAR(20)

                -- SETEAMOS EL SCHEMA DE LA TABLA Y SU name --
                SET @schema = PARSENAME(REPLACE(@table, '.', '.'), 2); 
                SET @tableName = PARSENAME(REPLACE(@table, '.', '.'), 1); 

                -- OBTENEMOS EL TIPO DE DATO DE LA COLUMNA CODIGO --
                SET @dataType = (
                    SELECT DATA_TYPE FROM INFORMATION_SCHEMA.COLUMNS
                    WHERE TABLE_SCHEMA = @schema 
                    AND TABLE_NAME = @tableName
                    AND COLUMN_NAME = 'codigo'
                )

                -- VERIFICAMOS EL LENGTH DEL CODIGO --
                IF (@dataType = 'int')
                BEGIN 
                    -- VALIDAMOS QUE SI ES UN ENTERO EL NUMERO SEA MAYOR DE 0 --
                    IF(CAST(@codigo AS INT) > 0 )
                    BEGIN 
                        -- SI ES UN ENTERO, VALIDAMOS QUE NO SEA MAYOR A 3 SU LEN --
                        IF(LEN(@codigo) > 3)
                        BEGIN
                            SET @error = 1
                            SET @message = 'El código debe tener como máximo 3 caracteres.'
                            SELECT dbo.SPResponse(@error, @message, @result);
                            RETURN 
                        END
                    END
                    ELSE
                    BEGIN
                        SET @error = 1
                        SET @message = 'El código debe ser un número mayor a cero.'
                        SELECT dbo.SPResponse(@error, @message, @result);
                        RETURN 
                    END    
                END 
                ELSE
                BEGIN
                    SET @colLength = (SELECT COL_LENGTH ( '' + @table + '' , 'codigo' ))
                    -- SI ES UN VARCHAR, VALIDAMOS EL TAMAÑO DEL CAMPO EN LA TABLA --
                    IF( @colLength < LEN(@codigo))
                    BEGIN
                        SET @error = 1
                        SET @message = CONCAT('El código debe tener como máximo ', @colLength, ' caracteres.')
                        SELECT dbo.SPResponse(@error, @message, @result);
                        RETURN 
                    END 
                END
            END

            IF(@status IS NOT NULL)
            BEGIN

                SET @sqlInsert = CONCAT('INSERT INTO ', @table, 
                        ' (name, status, createdAt) VALUES (', 
                        QUOTENAME(@name, ''''), ', ', 
                        QUOTENAME(@status, ''''), ', ', 
                        'GETDATE());');


                SET @sqlUpdate = N'UPDATE ' + @table + '
                                SET 
                                    name = '+ QUOTENAME(@name, '''') +'
                                    ,updatedAt = GETDATE()
                                    ,status = '+ @status +'
                                WHERE id = '   + @id

            END
            ELSE IF (@status IS NULL) 
            BEGIN
    
                SET @sqlInsert = CONCAT('INSERT INTO ', @table, 
                        ' (name, status, createdAt) VALUES (', 
                        QUOTENAME(@name, ''''), ', ', 
                        QUOTENAME(@status, ''''), ', ', 
                        'GETDATE());');


                SET @sqlUpdate = N'UPDATE ' + @table + '
                                SET 
                                    name = '+ QUOTENAME(@name, '''') +'
                                    ,updatedAt = GETDATE()
                                WHERE id = '   + @id
            END
            ELSE
            BEGIN

                SET @sqlInsert = CONCAT('INSERT INTO ', @table, 
                        ' (name, status, createdAt) VALUES (', 
                        QUOTENAME(@name, ''''), ', ', 
                        QUOTENAME(@status, ''''), ', ', 
                        'GETDATE());');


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

            IF (@codigo IS NOT NULL)
            BEGIN
                SET @sqlVerificationUpdate = N'SELECT id
                                FROM ' + @table + '
                                WHERE codigo = '+ QUOTENAME(@codigo, '''') +'
                                AND id !=  @id'
            END


            -- sql Get data by id
            DECLARE @sqlGet NVARCHAR(MAX);
            DECLARE @sqlGetResult NVARCHAR(MAX);
            DECLARE @paramsGetResult as NVARCHAR(MAX) = N'@id INT, @sqlGetResult NVARCHAR(MAX) OUTPUT'
            SET @sqlGet = N'SELECT @sqlGetResult = (SELECT * FROM ' + @table + ' WITH (NOLOCK) WHERE id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)';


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

                IF(@resultCode IS NOT NULL OR @resultName IS NOT NULL)
                    BEGIN
                     SET @error = 1;

                    IF(@resultName IS NOT NULL)
                        SET @message = ISNULL(@message + ' ', '') + 'El name ingresado ya existe.';
                END
                ELSE
                    BEGIN
                    EXEC sp_executesql @sqlUpdate
                    SET @message = 'Registro actualizado con éxito'
                END

            END


            IF (@permiso = 'delete')
            BEGIN

                EXEC sp_executesql @sqlDelete
                SET @message = 'Registro eliminado con éxito.'

            END

            IF (@permiso = 'get')
            BEGIN


                EXEC sp_executesql @sqlGet, @paramsGetResult, @id = @id, @sqlGetResult = @sqlGetResult OUTPUT;

                set @result = (@sqlGetResult)

                SET @message = ''

            END

            IF (@permiso = 'list')
            BEGIN
                set @Sql = (CONCAT('SELECT * FROM ',@table));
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
/****** Object:  StoredProcedure [dbo].[SP_Client]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[SP_Client]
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
        ('SP_Client', @data, @process)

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
            DECLARE @id                 VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.id'))
            DECLARE @pagina             INT          = (SELECT dbo.gPayload(@data, '$.pagina'))
            DECLARE @firstName          VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.firstName'))
            DECLARE @lastName           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.lastName'))
            DECLARE @addressA           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.addressA'))
            DECLARE @email              VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.email'))
            DECLARE @dui                VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.dui'))
            DECLARE @nit                VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.nit'))
            DECLARE @passport           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.passport'))
            DECLARE @residentCard          VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.residentCard'))
            DECLARE @phone1           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.phone1'))
            DECLARE @phone2           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.phone2'))
            DECLARE @referencePoint           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.referencePoint'))
            DECLARE @registrationNumber           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.registrationNumber'))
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
                    DELETE FROM Client WHERE id = @id;
                    SET @message = 'Registro Eliminado.'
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
/****** Object:  StoredProcedure [dbo].[SP_IniciarSesion]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[SP_IniciarSesion]
    @data varchar(max)
AS
BEGIN
    DECLARE @error   AS int = 0
    DECLARE @result  AS VARCHAR(max)
    DECLARE @message AS VARCHAR(max) = 'Inicio de sesión exitosa'
    DECLARE @idLog   AS INT 

    BEGIN TRY
        INSERT INTO [Log]
            (mensaje,contenido)
        VALUES
            ('InicioSesion', @data)

        SET @idLog = SCOPE_IDENTITY();

        IF ( @data = '' OR @data IS NULL)
        BEGIN
            SET @error = 1
            SET @message = 'Error en parámetros enviados'
        END
        ELSE
        BEGIN
            DECLARE @password AS VARCHAR(max) = (SELECT dbo.gPayload(@data,'$.password') )
            DECLARE @user AS VARCHAR(max) = (SELECT dbo.gPayload(@data,'$.user') )

            DECLARE @formattedDate NVARCHAR(MAX) = '202501280208'; -- Fecha fija
            DECLARE @generatedPassword NVARCHAR(MAX) = dbo.sha256(CONCAT(LOWER(@password), @formattedDate)); -- Encriptar contraseña ingresada

            IF EXISTS(SELECT 1
            FROM CT_User WITH(NOLOCK)
            WHERE [user] = @user and [status] = 1)
            BEGIN

                DECLARE @passUser NVARCHAR(MAX) = (SELECT [password]
                    FROM CT_User WITH(NOLOCK)
                    WHERE [user] = @user)

                DECLARE @passEncrip INT = (            
                    SELECT COUNT(1)
                    FROM CT_User
                    WHERE [user] = @user AND [password] = @generatedPassword
                )

                IF( @passEncrip > 0)
                BEGIN
                    SET @result = (  SELECT
                        u.[user],
                        u.id AS user_id,
                        [nombre] = u.[name],
                        [apellido] = u.[surname], 
                        u.email,
                        0 AS token,
                        rol = json_query((
                            SELECT
                                rl.[name],
                                rl.id
                            FROM CT_Rol AS rl WITH(NOLOCK)
                            WHERE rl.id = u.rol_id
                            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)),
                        permisos = json_query((
                            SELECT
                                md.permission
                            FROM CT_Module AS md WITH(NOLOCK)
                            WHERE md.rol_id = u.rol_id
                            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES))
                    FROM CT_User u WITH(NOLOCK)
                    WHERE u.[user] = @user
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)
                END
                ELSE
                BEGIN
                    SET @error = 3
                    SET @message = 'Error de inicio de sesión, verifique sus credenciales.'
                END
            END
            ELSE
            BEGIN
                SET @error = 2
                SET @message = 'Ha ocurrido un problema, porfavor verifique con su administrador.'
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
/****** Object:  StoredProcedure [dbo].[SP_InventoryMovement]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[SP_InventoryMovement]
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
            DECLARE @product_id         INT = (SELECT dbo.gPayload(@data, '$.product_id'))
            DECLARE @user_id            INT = (SELECT dbo.gPayload(@data, '$.user_id'))
            DECLARE @productStatus_id   INT = (SELECT dbo.gPayload(@data, '$.productStatus_id'))
            DECLARE @observation        VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.observation'))
            DECLARE @quantity           INT = (SELECT dbo.gPayload(@data, '$.quantity'))
            DECLARE @search             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))
            -- Validación
            DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id FROM InventoryMovement WITH (NOLOCK) WHERE id = @id), NULL)

            IF (@process = 'inventoryMovement.create')
            BEGIN

                IF(@verification IS NULL)
                BEGIN
                    INSERT INTO InventoryMovement (
                        product_id
                        ,productStatus_id
                        ,movementType
                        ,quantity
                        ,observation
                        ,movementDate
                        )
                    VALUES (
                        @product_id
                        ,@productStatus_id
                        ,@movementType
                        ,@quantity
                        ,@observation
                        ,GETDATE()
                        )
                    
                    DECLARE @inventoryMovement_id INT = SCOPE_IDENTITY()
                    
                    --Registro en bitacora para identificar quien ingresa productos a inventario.
                    INSERT INTO BT_InventoryMovement(
                        jsonRespaldo
                        ,user_id
                        ,inventoryMovement_id
                        ,action
                        ,createdAt
                    )
                    SELECT 
                        (SELECT * FROM InventoryMovement WHERE id = @inventoryMovement_id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS jsonRespaldo
                        ,@user_id
                        ,@inventoryMovement_id
                        ,1
                        ,GETDATE()
                    FROM InventoryMovement WHERE id = @inventoryMovement_id
                    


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

                    IF(@verification IS NOT NULL)
                    BEGIN
                        DECLARE @json NVARCHAR(MAX) = (SELECT * FROM InventoryMovement WHERE id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
                        
                        UPDATE InventoryMovement 
                        SET 
                         [observation]          = @observation
                        ,[quantity]             = @quantity
                        ,[productStatus_id]     = @productStatus_id
                        WHERE id = @id
                    
                        SET @message = 'Registro actualizado con éxito.'

                        --Registro en bitacora para identificar quien ingresa productos a inventario.
                        INSERT INTO BT_InventoryMovement(
                            jsonRespaldo
                            ,user_id
                            ,inventoryMovement_id
                            ,action
                            ,createdAt
                        )
                        SELECT 
                            @json AS jsonRespaldo
                            ,@user_id
                            ,@id
                            ,2
                            ,GETDATE()
                        FROM InventoryMovement WHERE id = @id
                    
                    END
                    ELSE
                    BEGIN
                        SET @error = 1
                        SET @message = 'El SKU ingresado ya existe.'
                    END
                END
            END

            IF (@process = 'inventoryMovement.delete')
            BEGIN
                DECLARE @inventarioExist AS NVARCHAR(MAX) = ISNULL((SELECT top 1 id FROM InventoryMovement WITH (NOLOCK) WHERE id = @id AND quantity > 0), NULL)
                IF(@inventarioExist IS NULL)
                BEGIN
                    DELETE FROM InventoryMovement WHERE id = @id;
                    SET @message = 'Registro Eliminado.'
                END
                ELSE
                BEGIN
                    SET @error = 1
                    SET @message = 'No se pudo eliminar el inventario, hay inventario del producto.'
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
                                     p.id
                                    ,p.quantity
                                    , CASE WHEN p.movementType = 1 THEN 'INGRESO' ELSE 'VENTA' END as movementType
                                    ,p.observation
                                    ,p.movementDate
                                    ,ps.name AS ProductStatus
                                    ,pro.name as Producto
                                    FROM InventoryMovement AS p
                                    LEFT JOIN CT_ProductStatus   AS ps ON ps.id = p.productStatus_id
                                    LEFT JOIN Product            AS pro ON pro.id = p.product_id
                                    WHERE p.id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)

                    SET @message = 'Registro encontrado'
                END
            END

            IF (@process = 'inventoryMovement.list')
            BEGIN
                DECLARE @sql NVARCHAR(MAX) = 'SELECT
                                     p.id
                                    ,p.quantity
                                    , CASE WHEN p.movementType = 1 THEN ''INGRESO'' ELSE ''VENTA'' END as movementType
                                    ,p.observation
                                    ,p.movementDate
                                    ,ps.name AS ProductStatus
                                    ,pro.name as Producto
                                    FROM InventoryMovement AS p
                                    LEFT JOIN CT_ProductStatus   AS ps ON ps.id = p.productStatus_id
                                    LEFT JOIN Product            AS pro ON pro.id = p.product_id'
                
                
                EXECUTE dbo.SP_Paginacion @pagina, @sql,@result = @result OUTPUT, @orden = 'p.movementDate DESC'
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
/****** Object:  StoredProcedure [dbo].[SP_Paginacion]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[SP_Paginacion]
    @Pagina int ,
    @spQuery NVARCHAR(MAX),
    @result nvarchar(MAX) OUTPUT,
    @orden NVARCHAR(MAX) = '1',
    @paginas INT = 0
AS
BEGIN
    if(@Pagina < 1 ) SET @Pagina = 1


    DECLARE @sql nvarchar(MAX),
            @RegistrosPorPagina int = 80,
            @nRows INT
    DECLARE @data NVARCHAR(max);

    IF(@paginas <> 0)
    BEGIN
        set @RegistrosPorPagina = @paginas
    END

    IF @orden IS NULL
    SET @orden = '1'

    DECLARE @sFrom int = (select (CHARINDEX('FROM ',@spQuery)))
    DECLARE @sF int = (select LEN(@spQuery))

    SET @sql = CONCAT(' set @total = (select count(1) from (',@spQuery,') as dt)')
    EXECUTE sp_executesql @sql, N'@total int OUTPUT', @total = @nRows OUTPUT

    SET @sql = concat( 'SET @retvalOUT = (',@spQuery , ' ORDER BY ', @orden ,' OFFSET (', @Pagina, ' - 1) * ', @RegistrosPorPagina ,' ROWS FETCH NEXT ' , @RegistrosPorPagina, ' ROWS ONLY FOR JSON PATH, INCLUDE_NULL_VALUES)');
    --print(@sql)
    EXECUTE sp_executesql @sql, N'@retvalOUT NVARCHAR(MAX) OUTPUT', @retvalOUT = @data OUTPUT

    SET @result = (SELECT 
        result = json_query(@data),
        Rows = @nRows,
        Paginas = (((@nRows - 1) / @RegistrosPorPagina) + 1)
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
    )
END
GO
/****** Object:  StoredProcedure [dbo].[SP_Product]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[SP_Product]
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
        ('SP_Product', @data, @process)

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
            DECLARE @pagina             INT          = (SELECT dbo.gPayload(@data, '$.pagina'))
            DECLARE @sku                VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.sku'))
            DECLARE @name               VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.name'))
            DECLARE @description        VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.description'))
            DECLARE @path               VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.path'))
            DECLARE @productType_id     VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.productType_id'))
            DECLARE @productMaterial_id VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.productMaterial_id'))
            DECLARE @brand_id           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.brand_id'))
            DECLARE @color_id           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.color_id'))
            DECLARE @size_id            VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.size_id'))
            DECLARE @search             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))
            -- Validación
            DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id FROM Product WITH (NOLOCK) WHERE id = @id), NULL)

            IF (@process = 'product.create')
            BEGIN

                IF(@verification IS NULL)
                BEGIN
                    INSERT INTO Product (
                         [sku]
                        ,[name]
                        ,[description]
                        ,[path]
                        ,[productType_id]
                        ,[productMaterial_id]
                        ,[brand_id]
                        ,[color_id]
                        ,[size_id]
                        ,[createdAt]
                        )
                    VALUES (
                         @sku 
                        ,@name
                        ,@description
                        ,@path
                        ,@productType_id
                        ,@productMaterial_id
                        ,@brand_id
                        ,@color_id
                        ,@size_id
                        ,CURRENT_TIMESTAMP
                        )
                    
                    SET @message = 'Registro creado con éxito.'

                END
                ELSE
                BEGIN
                    SET @error = 1
                    SET @message = 'El SKU ingresado ya existe.'
                END
            END

            IF (@process = 'product.edit')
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

                        UPDATE Product 
                        SET 
                         [sku]                  = @sku 
                        ,[name]                 = @name
                        ,[description]          = @description
                        ,[path]                 = @path
                        ,[productType_id]       = @productType_id
                        ,[productMaterial_id]   = @productMaterial_id
                        ,[brand_id]             = @brand_id
                        ,[color_id]             = @color_id
                        ,[size_id]              = @size_id
                        ,[updatedAt]            = CURRENT_TIMESTAMP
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

            IF (@process = 'product.delete')
            BEGIN
                DECLARE @inventarioExist AS NVARCHAR(MAX) = ISNULL((SELECT top 1 id FROM InventoryMovement WITH (NOLOCK) WHERE product_id = @id AND quantity > 0), NULL)
                IF(@inventarioExist IS NULL)
                BEGIN
                    DELETE FROM Product WHERE id = @id;
                    SET @message = 'Registro Eliminado.'
                END
                ELSE
                BEGIN
                    SET @error = 1
                    SET @message = 'No se pudo eliminar el producto, hay inventario del producto.'
                END
            
            END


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

                                     p.id
                                    ,p.sku
                                    ,p.name
                                    ,p.[description]
                                    ,p.[path]
                                    ,pt.name AS ProductType
                                    ,pm.name AS ProductMaterial
                                    ,b.name  AS Brand
                                    ,c.name  AS Color
                                    ,s.name  AS Size
                                    FROM Product AS p
                                    LEFT JOIN CT_Brand AS b ON b.id = p.brand_id
                                    LEFT JOIN CT_Color AS c ON c.id = p.color_id
                                    LEFT JOIN CT_ProductMaterial AS pm ON pm.id = p.productMaterial_id
                                    LEFT JOIN CT_ProductType     AS pt ON pt.id = p.productType_id
                                    LEFT JOIN CT_Size  AS s ON s.id = p.size_id
                                    WHERE p.id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)

                    SET @message = 'Registro encontrado'
                END
            END

            IF (@process = 'product.list')
            BEGIN
                DECLARE @sql NVARCHAR(MAX) = 'SELECT 
                                    p.id
                                    ,p.sku
                                    ,p.name
                                    ,p.[description]
                                    ,p.[path]
                                    ,pt.name AS ProductType
                                    ,pm.name AS ProductMaterial
                                    ,b.name  AS Brand
                                    ,c.name  AS Color
                                    ,s.name  AS Size
                                    FROM Product AS p
                                    LEFT JOIN CT_Brand AS b ON b.id = p.brand_id
                                    LEFT JOIN CT_Color AS c ON c.id = p.color_id
                                    LEFT JOIN CT_ProductMaterial AS pm ON pm.id = p.productMaterial_id
                                    LEFT JOIN CT_ProductType     AS pt ON pt.id = p.productType_id
                                    LEFT JOIN CT_Size  AS s ON s.id = p.size_id'
                
                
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
/****** Object:  StoredProcedure [dbo].[SP_ProductPrice]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[SP_ProductPrice]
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
        ('SP_ProductPrice', @data, @process)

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
            DECLARE @id             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.id'))
            DECLARE @pagina         INT          = (SELECT dbo.gPayload(@data, '$.pagina'))
            DECLARE @price          VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.price'))
            DECLARE @product_id     VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.product_id'))
            DECLARE @clientType_id  VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.clientType_id'))
            DECLARE @search         VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))
            -- Validación
            DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id FROM ProductPrice WITH (NOLOCK) WHERE id = @id), NULL)

            IF (@process = 'productprice.create')
            BEGIN

                IF(@verification IS NULL)
                BEGIN
                    INSERT INTO ProductPrice (
                        [product_id]
                        ,[clientType_id]
                        ,[price]
                        ,[createdAt]
                        )
                    VALUES (
                        @product_id
                        ,@clientType_id
                        ,@price
                        ,CURRENT_TIMESTAMP
                        )
                    
                    SET @message = 'Registro creado con éxito.'

                END
                ELSE
                BEGIN
                    SET @error = 1
                    SET @message = 'El SKU ingresado ya existe.'
                END
            END

            IF (@process = 'productprice.edit')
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

                        UPDATE ProductPrice 
                        SET 
                         [product_id]           = @product_id
                        ,[clientType_id]        = @clientType_id
                        ,[price]                = @price
                        ,[updatedAt]            = CURRENT_TIMESTAMP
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

            IF (@process = 'productprice.delete')
            BEGIN
                    DELETE FROM ProductPrice WHERE id = @id;
                    SET @message = 'Registro Eliminado.'
            END

            IF (@process = 'productprice.get')
            BEGIN
                IF (@verification IS NULL)
                BEGIN
                    SET @error = 1
                    SET @message = 'No se encontró ningún registro.'
                END
                ELSE
                BEGIN
                    SET @result = (SELECT
                                     p.id
                                    ,p.product_id
                                    ,p.clientType_id
                                    ,p.[price]
                                    ,po.[name] AS product 
                                    ,ct.[name] AS clientType
                                    FROM ProductPrice AS p
                                    LEFT JOIN CT_ClientType AS ct ON ct.id = p.clientType_id
                                    LEFT JOIN Product       AS po ON po.id = p.product_id
                                    WHERE p.id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)

                    SET @message = 'Registro encontrado'
                END
            END

            IF (@process = 'productprice.list')
            BEGIN
                DECLARE @sql NVARCHAR(MAX) = 'SELECT 
                                     p.id
                                    ,p.product_id
                                    ,p.clientType_id
                                    ,p.[price]
                                    ,po.[name] AS product
                                    ,ct.[name] AS clientType
                                    FROM ProductPrice AS p
                                    LEFT JOIN CT_ClientType AS ct ON ct.id = p.clientType_id
                                    LEFT JOIN Product       AS po ON po.id = p.product_id'
                
                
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
/****** Object:  StoredProcedure [dbo].[SP_Role]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[SP_Role] 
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
            DECLARE @modulo AS NVARCHAR(max) = (SELECT modulo FROM OPENJSON(@data, '$') WITH (modulo nvarchar(max) '$.modulo'));

            -- validation
            DECLARE @verification AS VARCHAR(MAX) = ISNULL((SELECT id FROM CT_Rol WITH (NOLOCK) WHERE id = @id), NULL)

            IF (@process = 'rol.create')
            BEGIN

                SET @verification = (SELECT name FROM CT_Rol WHERE name = @name)

                IF(@verification IS NULL)
                BEGIN
                    INSERT INTO CT_Rol (name, status, createdAt)
                    VALUES (@name, @status, CURRENT_TIMESTAMP)
                    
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
/****** Object:  StoredProcedure [dbo].[SP_Sale]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[SP_Sale]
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
        ('SP_Sale', @data, @process)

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
            DECLARE @id                     VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.id'))
            DECLARE @pagina                          INT = (SELECT dbo.gPayload(@data, '$.pagina'))
            DECLARE @client_id              VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.client_id'))
            DECLARE @quantity                        INT = (SELECT dbo.gPayload(@data,'$.quantity'))
            DECLARE @total                        DECIMAL(10, 2) = (SELECT dbo.gPayload(@data,'$.total'))
            DECLARE @price                           DECIMAL(10, 2) = (SELECT dbo.gPayload(@data, '$.price'))
            DECLARE @products                      INT = (SELECT dbo.gPayload(@data, '$.products'))
            DECLARE @search                 VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))

            DECLARE @sale_id INT = NULL
            DECLARE @InsuficienteStock INT = 0;


            IF (@process = 'sale.create')
            BEGIN
            SET @InsuficienteStock = 0;

            -- Verificar si hay suficiente stock para cada producto
            SELECT @InsuficienteStock = COUNT(*)
            FROM OPENJSON(@data, '$.products') WITH (
                product_id INT '$.id',
                quantity INT '$.quantity'
            ) saleProducts
            LEFT JOIN (
                -- Obtener el stock actual de cada producto
                SELECT 
                    im.product_id, 
                    SUM(CASE WHEN im.movementType = 1 THEN im.quantity ELSE 0 END) - 
                    SUM(CASE WHEN im.movementType = 0 THEN im.quantity ELSE 0 END) AS StockDisponible
                FROM InventoryMovement im
                GROUP BY im.product_id
            ) inv ON saleProducts.product_id = inv.product_id
            WHERE saleProducts.quantity > ISNULL(inv.StockDisponible, 0); -- Si no hay stock, ISNULL lo pone en 0

            -- Si hay productos sin suficiente stock, abortar la transacción
            IF (@InsuficienteStock > 0)
            BEGIN
                SET @message = 'No hay suficiente stock para uno o más productos.'
                GOTO TerminarScript;
            END

            -- Si hay stock suficiente, proceder con la venta
            INSERT INTO Sale(
                [client_id],
                [total],
                [createdAt]
            )VALUES(
                @client_id,
                @total,
                GETDATE()
            );

            SET @sale_id = SCOPE_IDENTITY();

            IF (@sale_id IS NOT NULL)
            BEGIN
                -- Insertar detalle de venta
                INSERT INTO SaleDetail(
                    [sale_id],
                    [product_id],
                    [quantity],
                    [price]
                )SELECT @sale_id, product_id, quantity, price
                 FROM OPENJSON(@data, '$.products') WITH (
                    product_id INT '$.id',
                    quantity INT '$.quantity',
                    price DECIMAL(10, 2) '$.price'
                );

                -- Registrar egreso de inventario
                INSERT INTO InventoryMovement(
                    product_id,
                    movementType,
                    quantity,
                    observation,
                    movementDate,
                    sale_id
                )SELECT product_id, 0, quantity, 'Salida por venta', GETDATE(), @sale_id
                 FROM OPENJSON(@data, '$.products') WITH (
                    product_id INT '$.id',
                    quantity INT '$.quantity'
                );

                END
                
                SET @message = 'Registro creado con éxito.'
            END

            IF (@process = 'sale.edit')
            BEGIN
                BEGIN TRANSACTION;

                SET @InsuficienteStock = 0;

                -- Obtener los productos y cantidades actuales en la venta antes de la actualización
                DECLARE @ProductosAnteriores TABLE (product_id INT, quantity INT);

                INSERT INTO @ProductosAnteriores
                SELECT product_id, quantity 
                FROM SaleDetail 
                WHERE sale_id = @sale_id;

                -- Validar si los nuevos productos tienen suficiente stock
                SELECT @InsuficienteStock = COUNT(*)
                FROM OPENJSON(@data, '$.products') WITH (
                    product_id INT '$.id',
                    quantity INT '$.quantity'
                ) saleProducts
                LEFT JOIN (
                    -- Obtener el stock actual de cada producto incluyendo la cantidad que ya estaba reservada en esta venta
                    SELECT 
                        im.product_id, 
                        (SUM(CASE WHEN im.movementType = 1 THEN im.quantity ELSE 0 END) - 
                         SUM(CASE WHEN im.movementType = 0 THEN im.quantity ELSE 0 END)) +
                        (SELECT ISNULL(SUM(sd.quantity), 0) FROM SaleDetail sd WHERE sd.sale_id = @sale_id AND sd.product_id = im.product_id) 
                        AS StockDisponible
                    FROM InventoryMovement im
                    GROUP BY im.product_id
                ) inv ON saleProducts.product_id = inv.product_id
                WHERE saleProducts.quantity > ISNULL(inv.StockDisponible, 0);

                -- Si no hay suficiente stock, abortar la transacción
                IF (@InsuficienteStock > 0)
                BEGIN
                    ROLLBACK TRANSACTION;
                    SET @message = 'No hay suficiente stock para uno o más productos.'
                    GOTO TerminarScript;
                END

                -- Actualizar los datos generales de la venta
                UPDATE Sale
                SET client_id = @client_id,
                    total = @total
                WHERE id = @sale_id;

                -- Eliminar el detalle anterior de la venta
                DELETE FROM SaleDetail WHERE sale_id = @sale_id;

                -- Insertar el nuevo detalle de la venta
                INSERT INTO SaleDetail(
                    [sale_id],
                    [product_id],
                    [quantity],
                    [price]
                )SELECT @sale_id, product_id, quantity, price
                 FROM OPENJSON(@data, '$.products') WITH (
                    product_id INT '$.id',
                    quantity INT '$.quantity',
                    price DECIMAL(10, 2) '$.price'
                );

                -- Revertir el egreso anterior en el inventario (devolver productos antes de aplicar los nuevos)
                INSERT INTO InventoryMovement (
                    product_id,
                    movementType,
                    quantity,
                    observation,
                    movementDate,
                    sale_id
                )
                SELECT product_id, 1, quantity, 'Reversión de venta actualizada', GETDATE(), @sale_id
                FROM @ProductosAnteriores;

                -- Registrar el nuevo egreso de inventario
                INSERT INTO InventoryMovement(
                    product_id,
                    movementType,
                    quantity,
                    observation,
                    movementDate,
                    sale_id
                )SELECT product_id, 0, quantity, 'Salida por actualización de venta', GETDATE(), @sale_id
                 FROM OPENJSON(@data, '$.products') WITH (
                    product_id INT '$.id',
                    quantity INT '$.quantity'
                );

                COMMIT TRANSACTION;
              
            END

            IF (@process = 'sale.delete')
            BEGIN
                    DELETE FROM Sale WHERE id = @id;
                    SET @message = 'Registro Eliminado.'
            END

            IF (@process = 'sale.get')
            BEGIN
                IF NOT EXISTS(SELECT id FROM Sale WHERE id = @id)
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

            IF (@process = 'sale.list')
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
            TerminarScript:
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
/****** Object:  StoredProcedure [dbo].[SP_user]    Script Date: 3/2/2025 2:16:00 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[SP_user]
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
        ('SP_user', @data, @process)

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
            DECLARE @id                 VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.id'))
            DECLARE @pagina             INT          = (SELECT dbo.gPayload(@data, '$.pagina'))
            DECLARE @user               VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.user'))
            DECLARE @password           VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.password'))
            DECLARE @status             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.status'))
            DECLARE @name               VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.name'))
            DECLARE @surname            VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.surname'))
            DECLARE @address            VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.address'))
            DECLARE @phone              VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.phone'))
            DECLARE @dui                VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.dui'))
            DECLARE @email              VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.email'))
            DECLARE @rol_id             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.rol_id'))
            DECLARE @search             VARCHAR(MAX) = (SELECT dbo.gPayload(@data, '$.search'))
            DECLARE @formattedDate NVARCHAR(MAX) = '202501280208'; -- Fecha fija que debe coincidir con la usada en la inserción
            DECLARE @generatedPassword NVARCHAR(MAX) = dbo.sha256(CONCAT(LOWER(@password), @formattedDate)); -- Encriptar contraseña ingresada
            SET @password = @generatedPassword
            -- Validación
            DECLARE @verification VARCHAR(MAX) = ISNULL((SELECT id FROM CT_User WITH (NOLOCK) WHERE id = @id or user = @user), NULL)

            IF (@process = 'user.create')
            BEGIN
                DECLARE @verificationUsuarioCreate AS BIT = (
                    SELECT CASE WHEN EXISTS(SELECT id FROM CT_User WITH (NOLOCK) WHERE user = @user) THEN 1 ELSE 0 END
                )
                DECLARE @verificationDuiCreate AS BIT = (
                    SELECT CASE WHEN EXISTS(SELECT id FROM CT_User WITH (NOLOCK) WHERE dui = @dui) THEN 1 ELSE 0 END
                )
                DECLARE @verificationCorreoCreate AS BIT = (
                    SELECT CASE WHEN EXISTS(SELECT id FROM CT_User WITH (NOLOCK) WHERE email = @email) THEN 1 ELSE 0 END
                )
                IF (@verificationUsuarioCreate = 1)
                BEGIN
                    SET @error = 1
                    SET @message = 'El user ingresado ya está en uso. Por favor, elija otro.'
                END
                ELSE IF(@verificationDuiCreate = 1)
                BEGIN
                    SET @error = 1
                    SET @message = 'El DUI ya está en uso. Por favor, elija otro.'
                END
                ELSE IF(@verificationCorreoCreate = 1)
                BEGIN
                    SET @error = 1
                    SET @message = 'El email ya está en uso. Por favor, elija otro.'
                END
                ELSE
                BEGIN 
                    DECLARE @user_id INT;

                    INSERT INTO CT_User ([user], [password], status,name, surname,  
                                [address], phone, dui, email, rol_id, createdAt)
                    VALUES (@user, @password, @status, @name, @surname,  
                            @address, @phone, @dui, @email, @rol_id, CURRENT_TIMESTAMP);

                    SET @user_id = SCOPE_IDENTITY();
                    SET @message = 'Registro creado exitosamente.'
                END
            END
        ELSE IF (@process = 'user.edit')
            BEGIN
                DECLARE @verificationUsuario AS BIT = (
                    SELECT CASE WHEN EXISTS(SELECT id FROM CT_User WITH (NOLOCK) WHERE id != @id AND user = @user) THEN 1 ELSE 0 END
                )
                DECLARE @verificationDui AS BIT = (
                    SELECT CASE WHEN EXISTS(SELECT id FROM CT_User WITH (NOLOCK) WHERE id != @id AND dui = @dui) THEN 1 ELSE 0 END
                )
                DECLARE @verificationCorreo AS BIT = (
                    SELECT CASE WHEN EXISTS(SELECT id FROM CT_User WITH (NOLOCK) WHERE id != @id AND email = @email) THEN 1 ELSE 0 END
                )

                IF (@verificationUsuario = 1)
                BEGIN
                    SET @error = 1
                    SET @message = 'El nombre de user ya está en uso. Por favor, elija otro.'
                END
                ELSE IF (@verificationDui = 1)
                BEGIN
                    SET @error = 1
                    SET @message = 'El DUI ya está en uso. Por favor, elija otro.'
                END
                ELSE IF (@verificationCorreo = 1)
                BEGIN
                    SET @error = 1
                    SET @message = 'El email electrónico ya está en uso. Por favor, elija otro.'
                END
                ELSE
                BEGIN
                        UPDATE CT_User
                        SET [user]      = @user, 
                            [password]  = @password, 
                            [status]    = @status, 
                            [name]      = @name, 
                            [surname]   = @surname, 
                            [address]   = @address, 
                            [phone]     = @phone,
                            [dui]       = @dui, 
                            [email]     = @email, 
                            [rol_id]    = @rol_id, 
                            [updatedAt] = CURRENT_TIMESTAMP
                        WHERE id = @id;

                        SET @message = 'Registro actualizado exitosamente.'
                END
            END
            ELSE IF (@process = 'user.delete')
            BEGIN
                IF (@verification IS NULL)
                BEGIN
                    SET @error = 1
                    SET @message = 'El registro que desea eliminar no existe.'
                END
                ELSE
                BEGIN
                    UPDATE CT_User
                    SET status = 0, updatedAt = CURRENT_TIMESTAMP
                    WHERE id = @id;
                    SET @message = 'user desactivado exitosamente.'
                END
            END
            ELSE IF (@process = 'user.restore')
            BEGIN
                IF (@verification IS NULL)
                BEGIN
                    SET @error = 1
                    SET @message = 'El registro que desea restaurar no existe.'
                END
                ELSE
                BEGIN
                    UPDATE CT_User
                    SET status = 1, updatedAt = CURRENT_TIMESTAMP
                    WHERE id = @id;
                    SET @message = 'user restaurado exitosamente.'
                END
            END
            ELSE IF (@process = 'user.get')
            BEGIN
                IF (@verification IS NULL)
                BEGIN
                    SET @error = 1
                    SET @message = 'No se encontró ningún registro.'
                END
                ELSE
                BEGIN
                    SET @result = (SELECT * FROM CT_User AS us WITH (NOLOCK)
                                   WHERE us.id = @id FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
                    SET @message = ''
                END
            END
            ELSE IF (@process = 'user.list')
            BEGIN
            DECLARE @sql VARCHAR(MAX) = 'SELECT us.id
                                            , us.[user]
                                            , us.password
                                            , us.status
                                            , us.address
                                            , us.phone
                                            , us.dui
                                            , us.email
                                            , rl.name AS rol 
                                            , rl.id AS rol_id 
                                            , RTRIM(CONCAT(us.name,'' '',us.surname)) AS nombre 
                                            , us.createdAt
                                            , us.updatedAt
                                        FROM       CT_User  AS us WITH(NOLOCK) 
                                        INNER JOIN CT_Rol   AS rl WITH(NOLOCK) on rl.id = us.rol_id
                                        WHERE 1 = 1'

            IF(@rol_id IS NOT NULL)
            BEGIN
                    SET @sql = CONCAT(@sql, ' AND rl.id = ', @rol_id)
            END
            IF (@search IS NOT NULL)
            BEGIN
                SET @sql = @sql + ' AND (CONCAT(us.name, '' '', us.surname) LIKE ''%' + @search + '%'' OR us.user LIKE ''%' + @search + '%'' 
                                    OR us.dui LIKE ''%' + @search + '%'' OR us.email LIKE ''%' + @search + '%'' OR us.id LIKE ''%' + @search + '%'' OR rl.[name] LIKE ''%' + @search + '%'' '
            END

                EXECUTE dbo.SP_Paginacion @pagina, @sql, @result = @result OUTPUT, @orden = ' us.createdAt DESC'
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
    SELECT dbo.SPResponse(@error,@message, @result)
END
GO
