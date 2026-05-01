namespace APIProcedimientos.Dtos.Request
{
    public class FacturaDto
    {
        public string Empresa { get; set; }
        public string Direccion { get; set; }
        public string TelefonoEmpresa { get; set; }
        public string NombreCliente { get; set; }
        public int venta_id { get; set; }
        public decimal TotalGlobal { get; set; }
        public List<ItemFacturaDto> Items { get; set; }
    }

    public class ItemFacturaDto
    {
        public string? DescripcionProducto { get; set; }
        public string? Sku { get; set; }

        public int Cantidad { get; set; }
        public decimal Precio { get; set; }
        public decimal TotalProducto { get; set; }
    }

    public class FacturaList
    {
        public int id { get; set; }
        public int pagina { get; set; }
    }
}
