namespace APIProcedimientos.Dtos.Request
{
    public class UserDto
    {
        public string? user { get; set; }
        public string? password { get; set; }
        public int? status { get; set; }
        public string? name { get; set; }
        public string? surname { get; set; }
        public string? address { get; set; }
        public string? phone { get; set; }
        public string? dui { get; set; }
        public string? email { get; set; }
        public int? rol_id { get; set; }
    }
    public class UsuarioList : PaginaSearchDto
    {
        public int? rol_id { get; set; }
    }
    public class  UpdateUserDto : UserDto
    {
        public int id { get; set; }
    }
}
