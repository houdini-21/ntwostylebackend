namespace APIProcedimientos.Dtos.Request
{
    public class ProductTypeDto
    {
        public string? name { get; set; }
        public string? status { get; set; }
    }

    public class  UpdateProductType : ProductTypeDto
    {
        public int id { get; set; }
    }
}
