namespace APIProcedimientos.Dtos.Request
{
    public class AjusteAveriaResponse
    {
        public List<AjusteAveriaDto> Result { get; set; }
        public int Rows { get; set; }
        public int Paginas { get; set; }
    }
}