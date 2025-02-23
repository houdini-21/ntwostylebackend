using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;

namespace APIProcedimientos.Migration.ModelsMigration
{
    public class BT_InventoryMovement
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int id { get; set; }

        [Required]
        public string jsonRespaldo { get; set; }

        [Required]
        public int user_id { get; set; }

        [Required]
        public int inventoryMovement_id { get; set; }

        [Required]
        public DateTime createdAt { get; set; } = DateTime.Now;

        public int? action { get; set; }

        // Propiedades de navegación
        public virtual User user { get; set; }
        public virtual InventoryMovement inventoryMovement { get; set; }
    }
}
