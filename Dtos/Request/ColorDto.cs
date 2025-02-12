namespace APIProcedimientos.Dtos.Request
{
    public class ColorDto
    {
        public string name { get; set; }
        public int status { get; set; }
    }
    public class ColorUpdateDto : ColorDto
    {
        public int id { get; set; }
    }
}
