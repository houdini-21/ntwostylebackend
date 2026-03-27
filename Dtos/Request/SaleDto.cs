namespace APIProcedimientos.Dtos.Request
{
    public class SaleDto
    {
        public int client_id { get; set; }
        public int? user_id { get; set; }
        public decimal total { get; set; }
        public string observation { get; set; }
        public int movementType { get; set; }


        public ProductsDto[] products { get; set; }

    }

    public class SaleDtoUpdate : SaleDto
    {
        public int id { get; set; }
    }

    public class ProductsDto
    {
        public int product_id { get; set; }
        public int quantity { get; set; }
        public int? productStatus_id { get; set; }

        public decimal price { get; set; }
    }
    
}
