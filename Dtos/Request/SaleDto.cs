namespace APIProcedimientos.Dtos.Request
{
    public class SaleDto
    {
        public int client_id { get; set; }
        public decimal total { get; set; }
        public ProductsDto[] products { get; set; }

    }

    public class ProductsDto
    {
        public int product_id { get; set; }
        public int quantity { get; set; }
        public decimal price { get; set; }
    }
}
