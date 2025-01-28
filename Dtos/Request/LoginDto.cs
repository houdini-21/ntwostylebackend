using System.ComponentModel.DataAnnotations;

namespace APIProcedimientos.Dtos.Request
{
    public class LoginDto
    {
        [Required]
        public String user { get; set; }
        [Required]
        public String password { get; set; }
    }
}
