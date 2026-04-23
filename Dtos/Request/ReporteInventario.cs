namespace APIProcedimientos.Dtos.Request
{
    public class InventoryResponse
    {
        public int Error { get; set; }
        public string Message { get; set; }
        public List<InventoryMovement>? Result { get; set; }
    }

    public class InventoryMovement
    {
        public int Id { get; set; }
        public string MovementType { get; set; }
        public string Observation { get; set; }
        public DateTime MovementDate { get; set; }
        public decimal? TotalVenta { get; set; }
        public decimal TotalVentaGeneral { get; set; }
        public string usuario { get; set; }
        public List<ProductItem> Products { get; set; }
    }
    public class ProductItem
    {
        public int Product_Id { get; set; }
        public string ProductName { get; set; }
        public string? sku { get; set; }
        public string ProductDescription { get; set; }
        public int ProductStatus_Id { get; set; }
        public string ProductStatus { get; set; }
        public int TotalQuantity { get; set; }
        public decimal TotalPrice { get; set; }
    }
}
