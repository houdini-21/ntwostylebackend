using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;

namespace APIProcedimientos.Migration.ModelsMigration
{
    public class User
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int id { get; set; }

        [Required, MaxLength(100)]
        public string user { get; set; }

        [Required, MaxLength(255)]
        public string password { get; set; }

        [Required, MaxLength(255)]
        public string name { get; set; }

        [Required, MaxLength(255)]
        public string surname { get; set; }

        [Required, MaxLength(255)]
        public string address { get; set; }

        [Required, MaxLength(9)]
        public string phone { get; set; }

        [Required, MaxLength(10)]
        public string dui { get; set; }

        [MaxLength(100)]
        public string email { get; set; }

        [Required]
        public bool status { get; set; }

        [Required]
        public int rol_id { get; set; } // Mapea la columna 'rol_id'

        public virtual Role Role { get; set; }

        [Required]
        public DateTime createdAt { get; set; }

        public DateTime? updatedAt { get; set; }
    }
}
