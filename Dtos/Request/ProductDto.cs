namespace APIProcedimientos.Dtos.Request
{
    public class    ProductDto
    {
        public string sku { get; set; }
        public string name { get; set; }
        public string description { get; set; }
        public string? path { get; set; }
        public int? status { get; set; }
        public IFormFile? image_path { get; set; }
        public int productType_id { get; set; }
        public int productMaterial_id { get; set; }
        public int brand_id { get; set; }
        public int color_id { get; set; }
        public int size_id { get; set; }
    }
    public class UpdateProductDto: ProductDto
    {
        public int id { get; set; }
    }

    public class ProductoList
    {
        public int pagina { get; set; }
        public string? search { get; set; }
        public int? productType_id { get; set; }
        public int? productMaterial_id { get; set; }
        public int? brand_id { get; set; }
        public int? color_id { get; set; }
        public int? size_id { get; set; }
        public int? status { get; set; }
    }
    public class ChangeStatus
    {
        public int id { get; set; }
        public int status { get; set; }
    }
}
