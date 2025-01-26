namespace APIProcedimientos.Dtos.Request
{
    public class SizeDto
    {
        public string name { get; set; }
        public int status {  get; set; }

    }
    public class SizeUpdateDto: SizeDto
    {
        public int id { get; set; }
    }
}
