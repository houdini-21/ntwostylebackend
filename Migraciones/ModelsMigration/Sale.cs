using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;

namespace APIProcedimientos.Migration.ModelsMigration
{
    public class Sale
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int id { get; set; }

        [Required]
        public int client_id { get; set; }

        [Required]
        [Column(TypeName = "decimal(10, 2)")]
        public decimal total { get; set; }

        [Required]
        public DateTime createdAt { get; set; } = DateTime.Now;

        // Propiedad de navegación
        public virtual Client client { get; set; }

        public virtual ICollection<SaleDetail> saleDetails { get; set; }
    }
}
