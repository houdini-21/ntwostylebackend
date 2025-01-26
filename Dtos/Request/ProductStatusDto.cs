namespace APIProcedimientos.Dtos.Request
{
    public class ProductStatusDto
    {
        public string name { get; set; }
        public int status { get; set; }
    }
    public class ProductStatusUpdateDto : ProductStatusDto
    {
        public int id { get; set; }
    }
}
