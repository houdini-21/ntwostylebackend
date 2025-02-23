using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;

namespace APIProcedimientos.Migration.ModelsMigration
{
    public class Product
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int id { get; set; }

        [Required]
        [MaxLength(15)]
        public string sku { get; set; }

        [Required]
        [MaxLength(100)]
        public string name { get; set; }

        [Required]
        [MaxLength(255)]
        public string description { get; set; }

        public string path { get; set; }

        [Required]
        public int productType_id { get; set; }

        [Required]
        public int productMaterial_id { get; set; }

        [Required]
        public int brand_id { get; set; }

        [Required]
        public int color_id { get; set; }

        [Required]
        public int size_id { get; set; }

        [Required]
        public DateTime createdAt { get; set; } = DateTime.Now;

        public DateTime? updatedAt { get; set; }

        // Propiedades de navegación para las claves foráneas
        public virtual Brand brand { get; set; }
        public virtual Color color { get; set; }
        public virtual ProductMaterial productMaterial { get; set; }
        public virtual ProductType productType { get; set; }
        public virtual Size size { get; set; }
    }
}
