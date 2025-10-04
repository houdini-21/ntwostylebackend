namespace APIProcedimientos.Dtos.Request
{
    public class InventoryMovementDto
    {
        public int movementType{ get; set; }
        public string observation { get; set; }
        public int? user_id { get; set; }

        public Products[] products { get; set; }
    }

    public class InventoryMovementUpdateDto
    {
        public string observation { get; set; }
        public int? user_id { get; set; }

        public Products[] products { get; set; }

        public int id { get; set; }
    }
    public class Products
    {
        public int product_id { get; set; }
        public decimal price { get; set; }
        public int productStatus_id { get; set; }
        public int quantity { get; set; }
    }
    public class ListInventoryMovement
    {
        public int pagina { get; set; }
        public int? reporte { get; set; }
        public string? search { get; set; }
        public int? movementType{ get; set; }
        public DateTime? startDate { get; set; }
        public DateTime? endDate { get; set; }
    }
}
