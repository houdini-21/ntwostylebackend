using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;

namespace APIProcedimientos.Migration.ModelsMigration
{
    public class InventoryMovement
    {

        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int id { get; set; }

        [Required]
        public int product_id { get; set; }

        [Required]
        public bool movementType { get; set; }

        [Required]
        public int quantity { get; set; }

        [MaxLength(255)]
        public string observation { get; set; }

        public int? sale_id { get; set; }

        public int? productStatus_id { get; set; }

        [Required]
        public DateTime movementDate { get; set; } = DateTime.Now;

        // Propiedades de navegación
        public virtual Product product { get; set; }
        public virtual Sale sale { get; set; }
        public virtual ProductStatus productStatus { get; set; }
    }
}
