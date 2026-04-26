namespace APIProcedimientos.Dtos.Request
{
    public class SaleReturnDto
    {
        public int user_id { get; set; }
        public int client_id { get; set; }
        public decimal total { get; set; }
        public int movementType { get; set; }
        public string? observation { get; set; }
        public Products[] products { get; set; }
    }
}