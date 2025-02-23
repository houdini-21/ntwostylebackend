using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;

namespace APIProcedimientos.Migration.ModelsMigration
{
    public class SaleDetail
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int id { get; set; }

        [Required]
        public int sale_id { get; set; } // Esta es la clave foránea, no la propiedad `SaleId`

        [Required]
        public int product_id { get; set; }

        [Required]
        public int quantity { get; set; }

        [Required]
        [Column(TypeName = "decimal(10, 2)")]
        public decimal price { get; set; }

        // Propiedades de navegación
        public virtual Sale sale { get; set; }
        public virtual Product product { get; set; }
    }

}
