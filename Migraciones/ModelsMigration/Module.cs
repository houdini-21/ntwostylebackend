using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;
using System.Data;

namespace APIProcedimientos.Migration.ModelsMigration
{
    public class Module
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]

        public int id { get; set; }

        [Required]
        public string permission { get; set; }

        [Required]
        public int rol_id { get; set; }
        [Required]
        public DateTime createdAt { get; set; }

        public DateTime? updatedAt { get; set; }

        public Role Role { get; set; } // Relación con la tabla de roles
    }
}
