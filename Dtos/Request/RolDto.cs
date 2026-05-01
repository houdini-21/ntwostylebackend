namespace APIProcedimientos.Dtos.Request
{
    public class RolDto
    {
        public string name { get; set; }
        public int? status { get; set; }
        public string description { get; set; }
        public string modulo { get; set; }

    }
    public class RolUpdateDto : RolDto
    {
        public int id { get; set; }
    }
}
