namespace APIProcedimientos.Dtos.Request
{
    public class InventoryAdjustmentDto
    {
        public int user_id { get; set; }
        public AdjustmentProduct[] products { get; set; }
    }

    public class AdjustmentProduct
    {
        public int product_id { get; set; }
        public int quantity { get; set; }
        public int fromStatus { get; set; }
        public int toStatus { get; set; }
        public string? reason { get; set; }
    }

    public class ListInventoryAdjustmentDto
    {
        public int Pagina { get; set; }
        public int? Reporte { get; set; }
        public int? product_id { get; set; }
        public DateTime? startDate { get; set; }
        public DateTime? endDate { get; set; }
    }

    public class GetInventoryAdjustmentDto
    {
        public int adjustmentId { get; set; }
        public string origen { get; set; }
        public int? productId { get; set; } // solo necesario cuando origen = "INGRESO"    }
    }
}