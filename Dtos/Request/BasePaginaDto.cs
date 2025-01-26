namespace APIProcedimientos.Dtos.Request
{
    public class PaginaDto
    {
        public int pagina { get; set; }
    }
    public class PaginaSearchDto : PaginaDto
    {
        public string? search { get; set; }
    }
}
