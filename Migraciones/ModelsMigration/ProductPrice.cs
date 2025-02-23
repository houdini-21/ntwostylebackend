using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;

namespace APIProcedimientos.Migration.ModelsMigration
{
    public class ProductPrice
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int id { get; set; }

        [Required]
        public int product_id { get; set; }

        [Required]
        public int clientType_id { get; set; }

        [Required]
        [Column(TypeName = "decimal(10, 2)")]
        public decimal price { get; set; }

        [Required]
        public DateTime createdAt { get; set; } = DateTime.Now;

        public DateTime? updatedAt { get; set; }

        // Propiedades de navegación
        public virtual Product product { get; set; }
        public virtual ClientType clientType { get; set; }
    }
}
