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
    public class ProductoReport
    {
        public int Id { get; set; }
        public string Sku { get; set; }
        public string Name { get; set; }
        public string Description { get; set; }
        public string Path { get; set; } // Ruta de la imagen
        public int Stock { get; set; }
        public bool Status { get; set; }
        public string ProductType { get; set; }
        public string ProductMaterial { get; set; }
        public string Brand { get; set; }
        public string Color { get; set; }
        public string Size { get; set; }
    }
    public class ProductListResultWrapper
    {
        public int Error { get; set; }
        public string Message { get; set; }
        public ProductListInnerResult Result { get; set; }
    }

    public class ProductListInnerResult
    {
        public List<ProductoReport> Result { get; set; }
        public int Rows { get; set; }
        public int Paginas { get; set; }
    }


    public class ChangeStatus
    {
        public int id { get; set; }
        public int status { get; set; }
    }
}
