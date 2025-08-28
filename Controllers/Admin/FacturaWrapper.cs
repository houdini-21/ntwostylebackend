using APIProcedimientos.Dtos.Request;

namespace APIProcedimientos.Controllers.Admin
{
    public class FacturaWrapper
    {
        public FacturaResult Result { get; set; }
    }

    public class FacturaResult
    {
        public List<FacturaDto> Result { get; set; }
        public int Rows { get; set; }
        public int Paginas { get; set; }
    }
}
