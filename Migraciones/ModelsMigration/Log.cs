using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace APIProcedimientos.Migration.ModelsMigration
{
    public class Log
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]

        public int id { get; set; }

        public string? mensaje { get; set; }

        public string? contenido { get; set; }

        public string? proceso { get; set; }

        public string? error { get; set; }

        public int? usuario_id { get; set; }

        public DateTime? fechaCreacion { get; set; }

        public DateTime? fechaActualizado { get; set; }
    }
}
