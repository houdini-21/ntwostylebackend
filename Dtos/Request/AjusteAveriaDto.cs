namespace APIProcedimientos.Dtos.Request
{
    public class AjusteAveriaDto
    {
        public int AdjustmentId { get; set; }
        public int ProductId { get; set; }
        public string ProductName { get; set; }
        public string Sku { get; set; }
        public int StockActivo { get; set; }
        public int StockAveriado { get; set; }
        public int CantidadAjustada { get; set; }
        public string FromStatus { get; set; }
        public string ToStatus { get; set; }
        public string Reason { get; set; }
        public string AjustadoPor { get; set; }
        public string ImagePath { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}