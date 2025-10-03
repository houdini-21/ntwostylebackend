using APIProcedimientos.Dtos.Request;

namespace APIProcedimientos.Controllers.Admin
{
    public class facturaResponse
    {
        public FacturaDto Result { get; set; }
        public int error { get; set; }
        public string message { get; set; }

    }
}
