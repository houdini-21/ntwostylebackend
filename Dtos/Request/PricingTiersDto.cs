namespace APIProcedimientos.Dtos.Request
{
    public class PricingTiersDto
    {
        public int productType_id { get; set; }
        public int minQuantity { get; set; }
        public int maxQuantity { get; set; }
        public double price { get; set; }

    }
    public class PricingTiersDtoUpdate : PricingTiersDto
    {
        public int id { get;set; }
    }
}
