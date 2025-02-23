using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;

namespace APIProcedimientos.Migration.ModelsMigration
{
    public class Client
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int id { get; set; }

        [Required]
        [MaxLength(100)]
        public string firstName { get; set; }

        [Required]
        [MaxLength(100)]
        public string lastName { get; set; }

        [Required]
        [MaxLength(255)]
        public string addressA { get; set; }

        [MaxLength(100)]
        [EmailAddress]
        public string email { get; set; }

        [MaxLength(10)]
        public string dui { get; set; }

        [MaxLength(17)]
        public string nit { get; set; }

        [MaxLength(15)]
        public string passport { get; set; }

        [MaxLength(20)]
        public string residentCard { get; set; }

        [Required]
        [MaxLength(9)]
        public string phone1 { get; set; }

        [MaxLength(9)]
        public string phone2 { get; set; }

        [MaxLength(255)]
        public string referencePoint { get; set; }

        [MaxLength(50)]
        public string registrationNumber { get; set; }

        [MaxLength(50)]
        public string businessActivity { get; set; }

        [Required]
        public int clientType_id { get; set; }

        [Required]
        public DateTime createdAt { get; set; } = DateTime.Now;

        public DateTime? updatedAt { get; set; }

        // Propiedad de navegación
        public virtual ClientType clientType { get; set; }
    }
}
