using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace APIProcedimientos.Migrations
{
    /// <inheritdoc />
    public partial class InitialCreate : Microsoft.EntityFrameworkCore.Migrations.Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "CT_Brand",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    name = table.Column<string>(type: "nvarchar(255)", maxLength: 255, nullable: false),
                    status = table.Column<bool>(type: "bit", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CT_Brand", x => x.id);
                });

            migrationBuilder.CreateTable(
                name: "CT_ClientType",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    name = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    status = table.Column<bool>(type: "bit", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CT_ClientType", x => x.id);
                });

            migrationBuilder.CreateTable(
                name: "CT_Color",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    name = table.Column<string>(type: "nvarchar(255)", maxLength: 255, nullable: false),
                    status = table.Column<bool>(type: "bit", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CT_Color", x => x.id);
                });

            migrationBuilder.CreateTable(
                name: "CT_ProductMaterial",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    name = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    status = table.Column<bool>(type: "bit", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CT_ProductMaterial", x => x.id);
                });

            migrationBuilder.CreateTable(
                name: "CT_ProductStatus",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    name = table.Column<string>(type: "nvarchar(255)", maxLength: 255, nullable: false),
                    status = table.Column<bool>(type: "bit", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CT_ProductStatus", x => x.id);
                });

            migrationBuilder.CreateTable(
                name: "CT_ProductType",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    name = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    status = table.Column<bool>(type: "bit", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CT_ProductType", x => x.id);
                });

            migrationBuilder.CreateTable(
                name: "CT_Rol",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    name = table.Column<string>(type: "nvarchar(255)", maxLength: 255, nullable: false),
                    status = table.Column<bool>(type: "bit", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CT_Rol", x => x.id);
                });

            migrationBuilder.CreateTable(
                name: "CT_Size",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    name = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    status = table.Column<bool>(type: "bit", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CT_Size", x => x.id);
                });

            migrationBuilder.CreateTable(
                name: "Log",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    mensaje = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    contenido = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    proceso = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    error = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    usuario_id = table.Column<int>(type: "int", nullable: true),
                    fechaCreacion = table.Column<DateTime>(type: "datetime2", nullable: true),
                    fechaActualizado = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Log", x => x.id);
                });

            migrationBuilder.CreateTable(
                name: "Client",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    firstName = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
                    lastName = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
                    addressA = table.Column<string>(type: "nvarchar(255)", maxLength: 255, nullable: false),
                    email = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
                    dui = table.Column<string>(type: "nvarchar(10)", maxLength: 10, nullable: false),
                    nit = table.Column<string>(type: "nvarchar(17)", maxLength: 17, nullable: false),
                    passport = table.Column<string>(type: "nvarchar(15)", maxLength: 15, nullable: false),
                    residentCard = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    phone1 = table.Column<string>(type: "nvarchar(9)", maxLength: 9, nullable: false),
                    phone2 = table.Column<string>(type: "nvarchar(9)", maxLength: 9, nullable: false),
                    referencePoint = table.Column<string>(type: "nvarchar(255)", maxLength: 255, nullable: false),
                    registrationNumber = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    businessActivity = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    clientType_id = table.Column<int>(type: "int", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Client", x => x.id);
                    table.ForeignKey(
                        name: "FK_Client_CT_ClientType_clientType_id",
                        column: x => x.clientType_id,
                        principalTable: "CT_ClientType",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CT_Module",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    permission = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    rol_id = table.Column<int>(type: "int", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CT_Module", x => x.id);
                    table.ForeignKey(
                        name: "FK_CT_Module_CT_Rol_rol_id",
                        column: x => x.rol_id,
                        principalTable: "CT_Rol",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CT_User",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    user = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
                    password = table.Column<string>(type: "nvarchar(255)", maxLength: 255, nullable: false),
                    name = table.Column<string>(type: "nvarchar(255)", maxLength: 255, nullable: false),
                    surname = table.Column<string>(type: "nvarchar(255)", maxLength: 255, nullable: false),
                    address = table.Column<string>(type: "nvarchar(255)", maxLength: 255, nullable: false),
                    phone = table.Column<string>(type: "nvarchar(9)", maxLength: 9, nullable: false),
                    dui = table.Column<string>(type: "nvarchar(10)", maxLength: 10, nullable: false),
                    email = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
                    status = table.Column<bool>(type: "bit", nullable: false),
                    rol_id = table.Column<int>(type: "int", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CT_User", x => x.id);
                    table.ForeignKey(
                        name: "FK_CT_User_CT_Rol_rol_id",
                        column: x => x.rol_id,
                        principalTable: "CT_Rol",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Product",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    sku = table.Column<string>(type: "nvarchar(15)", maxLength: 15, nullable: false),
                    name = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
                    description = table.Column<string>(type: "nvarchar(255)", maxLength: 255, nullable: false),
                    path = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    productType_id = table.Column<int>(type: "int", nullable: false),
                    productMaterial_id = table.Column<int>(type: "int", nullable: false),
                    brand_id = table.Column<int>(type: "int", nullable: false),
                    color_id = table.Column<int>(type: "int", nullable: false),
                    size_id = table.Column<int>(type: "int", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Product", x => x.id);
                    table.ForeignKey(
                        name: "FK_Product_CT_Brand_brand_id",
                        column: x => x.brand_id,
                        principalTable: "CT_Brand",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_Product_CT_Color_color_id",
                        column: x => x.color_id,
                        principalTable: "CT_Color",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_Product_CT_ProductMaterial_productMaterial_id",
                        column: x => x.productMaterial_id,
                        principalTable: "CT_ProductMaterial",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_Product_CT_ProductType_productType_id",
                        column: x => x.productType_id,
                        principalTable: "CT_ProductType",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_Product_CT_Size_size_id",
                        column: x => x.size_id,
                        principalTable: "CT_Size",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Sale",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    client_id = table.Column<int>(type: "int", nullable: false),
                    total = table.Column<decimal>(type: "decimal(10,2)", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Sale", x => x.id);
                    table.ForeignKey(
                        name: "FK_Sale_Client_client_id",
                        column: x => x.client_id,
                        principalTable: "Client",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "ProductPrice",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    product_id = table.Column<int>(type: "int", nullable: false),
                    clientType_id = table.Column<int>(type: "int", nullable: false),
                    price = table.Column<decimal>(type: "decimal(10,2)", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    updatedAt = table.Column<DateTime>(type: "datetime2", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ProductPrice", x => x.id);
                    table.ForeignKey(
                        name: "FK_ProductPrice_CT_ClientType_clientType_id",
                        column: x => x.clientType_id,
                        principalTable: "CT_ClientType",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_ProductPrice_Product_product_id",
                        column: x => x.product_id,
                        principalTable: "Product",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "InventoryMovement",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    product_id = table.Column<int>(type: "int", nullable: false),
                    movementType = table.Column<bool>(type: "bit", nullable: false),
                    quantity = table.Column<int>(type: "int", nullable: false),
                    observation = table.Column<string>(type: "nvarchar(255)", maxLength: 255, nullable: false),
                    sale_id = table.Column<int>(type: "int", nullable: true),
                    productStatus_id = table.Column<int>(type: "int", nullable: true),
                    movementDate = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_InventoryMovement", x => x.id);
                    table.ForeignKey(
                        name: "FK_InventoryMovement_CT_ProductStatus_productStatus_id",
                        column: x => x.productStatus_id,
                        principalTable: "CT_ProductStatus",
                        principalColumn: "id");
                    table.ForeignKey(
                        name: "FK_InventoryMovement_Product_product_id",
                        column: x => x.product_id,
                        principalTable: "Product",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_InventoryMovement_Sale_sale_id",
                        column: x => x.sale_id,
                        principalTable: "Sale",
                        principalColumn: "id");
                });

            migrationBuilder.CreateTable(
                name: "SaleDetail",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    sale_id = table.Column<int>(type: "int", nullable: false),
                    product_id = table.Column<int>(type: "int", nullable: false),
                    quantity = table.Column<int>(type: "int", nullable: false),
                    price = table.Column<decimal>(type: "decimal(10,2)", nullable: false),
                    Saleid = table.Column<int>(type: "int", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_SaleDetail", x => x.id);
                    table.ForeignKey(
                        name: "FK_SaleDetail_Product_product_id",
                        column: x => x.product_id,
                        principalTable: "Product",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_SaleDetail_Sale_Saleid",
                        column: x => x.Saleid,
                        principalTable: "Sale",
                        principalColumn: "id");
                    table.ForeignKey(
                        name: "FK_SaleDetail_Sale_sale_id",
                        column: x => x.sale_id,
                        principalTable: "Sale",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "BT_InventoryMovement",
                columns: table => new
                {
                    id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    jsonRespaldo = table.Column<string>(type: "nvarchar(max)", nullable: false),
                    user_id = table.Column<int>(type: "int", nullable: false),
                    inventoryMovement_id = table.Column<int>(type: "int", nullable: false),
                    createdAt = table.Column<DateTime>(type: "datetime2", nullable: false),
                    action = table.Column<int>(type: "int", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_BT_InventoryMovement", x => x.id);
                    table.ForeignKey(
                        name: "FK_BT_InventoryMovement_CT_User_user_id",
                        column: x => x.user_id,
                        principalTable: "CT_User",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_BT_InventoryMovement_InventoryMovement_inventoryMovement_id",
                        column: x => x.inventoryMovement_id,
                        principalTable: "InventoryMovement",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_BT_InventoryMovement_inventoryMovement_id",
                table: "BT_InventoryMovement",
                column: "inventoryMovement_id");

            migrationBuilder.CreateIndex(
                name: "IX_BT_InventoryMovement_user_id",
                table: "BT_InventoryMovement",
                column: "user_id");

            migrationBuilder.CreateIndex(
                name: "IX_Client_clientType_id",
                table: "Client",
                column: "clientType_id");

            migrationBuilder.CreateIndex(
                name: "IX_CT_Module_rol_id",
                table: "CT_Module",
                column: "rol_id");

            migrationBuilder.CreateIndex(
                name: "IX_CT_User_rol_id",
                table: "CT_User",
                column: "rol_id");

            migrationBuilder.CreateIndex(
                name: "IX_InventoryMovement_product_id",
                table: "InventoryMovement",
                column: "product_id");

            migrationBuilder.CreateIndex(
                name: "IX_InventoryMovement_productStatus_id",
                table: "InventoryMovement",
                column: "productStatus_id");

            migrationBuilder.CreateIndex(
                name: "IX_InventoryMovement_sale_id",
                table: "InventoryMovement",
                column: "sale_id");

            migrationBuilder.CreateIndex(
                name: "IX_Product_brand_id",
                table: "Product",
                column: "brand_id");

            migrationBuilder.CreateIndex(
                name: "IX_Product_color_id",
                table: "Product",
                column: "color_id");

            migrationBuilder.CreateIndex(
                name: "IX_Product_productMaterial_id",
                table: "Product",
                column: "productMaterial_id");

            migrationBuilder.CreateIndex(
                name: "IX_Product_productType_id",
                table: "Product",
                column: "productType_id");

            migrationBuilder.CreateIndex(
                name: "IX_Product_size_id",
                table: "Product",
                column: "size_id");

            migrationBuilder.CreateIndex(
                name: "IX_ProductPrice_clientType_id",
                table: "ProductPrice",
                column: "clientType_id");

            migrationBuilder.CreateIndex(
                name: "IX_ProductPrice_product_id",
                table: "ProductPrice",
                column: "product_id");

            migrationBuilder.CreateIndex(
                name: "IX_Sale_client_id",
                table: "Sale",
                column: "client_id");

            migrationBuilder.CreateIndex(
                name: "IX_SaleDetail_product_id",
                table: "SaleDetail",
                column: "product_id");

            migrationBuilder.CreateIndex(
                name: "IX_SaleDetail_sale_id",
                table: "SaleDetail",
                column: "sale_id");

            migrationBuilder.CreateIndex(
                name: "IX_SaleDetail_Saleid",
                table: "SaleDetail",
                column: "Saleid");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "BT_InventoryMovement");

            migrationBuilder.DropTable(
                name: "CT_Module");

            migrationBuilder.DropTable(
                name: "Log");

            migrationBuilder.DropTable(
                name: "ProductPrice");

            migrationBuilder.DropTable(
                name: "SaleDetail");

            migrationBuilder.DropTable(
                name: "CT_User");

            migrationBuilder.DropTable(
                name: "InventoryMovement");

            migrationBuilder.DropTable(
                name: "CT_Rol");

            migrationBuilder.DropTable(
                name: "CT_ProductStatus");

            migrationBuilder.DropTable(
                name: "Product");

            migrationBuilder.DropTable(
                name: "Sale");

            migrationBuilder.DropTable(
                name: "CT_Brand");

            migrationBuilder.DropTable(
                name: "CT_Color");

            migrationBuilder.DropTable(
                name: "CT_ProductMaterial");

            migrationBuilder.DropTable(
                name: "CT_ProductType");

            migrationBuilder.DropTable(
                name: "CT_Size");

            migrationBuilder.DropTable(
                name: "Client");

            migrationBuilder.DropTable(
                name: "CT_ClientType");
        }
    }
}
