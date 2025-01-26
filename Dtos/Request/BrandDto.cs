namespace APIProcedimientos.Dtos.Request
{
    public class BrandDto
    {
        public string name { get; set; }
        public int status { get; set; }

    }
    public class BrandUpdateDto: BrandDto
    {
        public int id { get; set; }
    }
}
