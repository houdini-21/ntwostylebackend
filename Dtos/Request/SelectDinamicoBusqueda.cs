namespace APIProcedimientos.Dtos.Request
{
    public class SelectDinamicoBusqueda
    {
        public string table { get; set; }
        public string labelField { get; set; }
        public string valueField { get; set; }
        public string? searchField { get; set; }
        public string? criteria { get; set; }
    }
}
