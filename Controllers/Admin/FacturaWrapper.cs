using APIProcedimientos.Dtos.Request;

namespace APIProcedimientos.Controllers.Admin
{
    public class facturaResponse
    {
        public int Error {get;set;}
        public string Message {get; set;}
        public FacturaDto Result { get; set; }
    }

    }
}
