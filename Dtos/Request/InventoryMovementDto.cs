namespace APIProcedimientos.Dtos.Request
{
    public class InventoryMovementDto
    {
        public int product_id { get; set; }
        public int movementType { get; set; }
        public int productStatus_id { get; set; }
        public int quantity { get; set; }
        public string observation { get; set; }
        public int? sale_id { get; set; }
        public int? user_id { get; set; }
    }

    public class InventoryMovementUpdateDto
    {
        public int productStatus_id { get; set; }

        public string observation { get; set; }
        public int quantity { get; set; }
        public int? user_id { get; set; }

        public int id { get; set; }
    }
}
