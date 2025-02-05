namespace APIProcedimientos.Dtos.Request
{
    public class ProductPriceDto
    {
        public int product_id { get; set; }
        public int clientType_id { get; set; }
        public double price { get; set; }
    }

    public class ProductPriceUpdateDto : ProductPriceDto
    {
        public int id { get; set; }
    }
}
