using APIProcedimientos.Migration.ModelsMigration;
using Microsoft.EntityFrameworkCore;

namespace APIProcedimientos.Migration.ModelsMigration
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options) : base(options) { }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // Indicar nombres de tablas si ya existen en BD
            modelBuilder.Entity<Brand>().ToTable("CT_Brand");
            modelBuilder.Entity<Color>().ToTable("CT_Color");
            modelBuilder.Entity<Size>().ToTable("CT_Size");
            modelBuilder.Entity<ProductStatus>().ToTable("CT_ProductStatus");
            modelBuilder.Entity<ProductType>().ToTable("CT_ProductType");
            modelBuilder.Entity<ProductMaterial>().ToTable("CT_ProductMaterial");
            modelBuilder.Entity<ProductPrice>().ToTable("ProductPrice");
            modelBuilder.Entity<Client>().ToTable("Client");
            modelBuilder.Entity<User>().ToTable("CT_User");
            modelBuilder.Entity<Role>().ToTable("CT_Rol");
            modelBuilder.Entity<Log>().ToTable("Log");
            modelBuilder.Entity<Module>().ToTable("CT_Module");
            modelBuilder.Entity<Sale>().ToTable("Sale");
            modelBuilder.Entity<SaleDetail>().ToTable("SaleDetail");
            modelBuilder.Entity<BT_InventoryMovement>().ToTable("BT_InventoryMovement");
            modelBuilder.Entity<InventoryMovement>().ToTable("InventoryMovement");
            modelBuilder.Entity<Product>().ToTable("Product");
            modelBuilder.Entity<ClientType>().ToTable("CT_ClientType");


            // Configuración explícita de claves foráneas

            // Client -> ClientType
            modelBuilder.Entity<Client>()
                .HasOne(c => c.clientType)
                .WithMany()
                .HasForeignKey(c => c.clientType_id);

            // User -> Role
            modelBuilder.Entity<User>()
                .HasOne(u => u.Role)
                .WithMany()
                .HasForeignKey(u => u.rol_id);

            // Module -> Role
            modelBuilder.Entity<Module>()
                .HasOne(m => m.Role)
                .WithMany()
                .HasForeignKey(m => m.rol_id);

            // Product -> Relaciones con las tablas catalogo
            modelBuilder.Entity<Product>()
                .HasOne(p => p.brand)
                .WithMany()
                .HasForeignKey(p => p.brand_id);

            modelBuilder.Entity<Product>()
                .HasOne(p => p.color)
                .WithMany()
                .HasForeignKey(p => p.color_id);

            modelBuilder.Entity<Product>()
                .HasOne(p => p.productMaterial)
                .WithMany()
                .HasForeignKey(p => p.productMaterial_id);

            modelBuilder.Entity<Product>()
                .HasOne(p => p.productType)
                .WithMany()
                .HasForeignKey(p => p.productType_id);

            modelBuilder.Entity<Product>()
                .HasOne(p => p.size)
                .WithMany()
                .HasForeignKey(p => p.size_id);

            // Sale -> Client
            modelBuilder.Entity<Sale>()
                .HasOne(s => s.client)
                .WithMany()
                .HasForeignKey(s => s.client_id);

            // ProductPrice -> Product y ClientType
            modelBuilder.Entity<ProductPrice>()
                .HasOne(pp => pp.product)
                .WithMany()
                .HasForeignKey(pp => pp.product_id);

            modelBuilder.Entity<ProductPrice>()
                .HasOne(pp => pp.clientType)
                .WithMany()
                .HasForeignKey(pp => pp.clientType_id);

            // InventoryMovement -> Product, Sale, ProductStatus
            modelBuilder.Entity<InventoryMovement>()
                .HasOne(im => im.product)
                .WithMany()
                .HasForeignKey(im => im.product_id);

            modelBuilder.Entity<InventoryMovement>()
                .HasOne(im => im.sale)
                .WithMany()
                .HasForeignKey(im => im.sale_id);

            modelBuilder.Entity<InventoryMovement>()
                .HasOne(im => im.productStatus)
                .WithMany()
                .HasForeignKey(im => im.productStatus_id);

            // SaleDetail -> Sale y Product
            modelBuilder.Entity<SaleDetail>()
                .HasOne(sd => sd.sale)
                .WithMany()
                .HasForeignKey(sd => sd.sale_id);

            modelBuilder.Entity<SaleDetail>()
                .HasOne(sd => sd.product)
                .WithMany()
                .HasForeignKey(sd => sd.product_id);

            // BT_InventoryMovement -> User y InventoryMovement
            modelBuilder.Entity<BT_InventoryMovement>()
                .HasOne(bt => bt.user)
                .WithMany()
                .HasForeignKey(bt => bt.user_id);

            modelBuilder.Entity<BT_InventoryMovement>()
                .HasOne(bt => bt.inventoryMovement)
                .WithMany()
                .HasForeignKey(bt => bt.inventoryMovement_id);
        }
    }
}