namespace APIProcedimientos.Dtos.Request
{
    public class ClientTypeDto
    {
        public string name { get; set; }
        public int status { get; set; }
    }
    public class ClientTypeUpdateDto : ClientTypeDto
    {
        public int id { get; set; }
    }
}
