namespace APIProcedimientos.Dtos.Request
{
    public class ProductMaterialDto
    {
        public string name { get; set; }
        public int status { get; set; }
    }
    public class UpdateProductMaterialDto : ProductMaterialDto
    {
        public int id { get; set; }
    }
}
