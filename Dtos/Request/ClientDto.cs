namespace APIProcedimientos.Dtos.Request
{
    public class ClientDto
    {
        public string firstName { get; set; }
        public string lastName { get; set; }
        public string? addressA { get; set; }
        public string? email { get; set; }
        public string? dui { get; set; }
        public string? nit { get; set; }
        public string? passport { get; set; }
        public string? residentCard { get; set; }
        public string? phone1 { get; set; }
        public string? phone2 { get; set; }
        public string? referencePoint { get; set; }
        public string? businessActivity { get; set; }
        public int clientType_id { get; set; }
        public string? registrationNumber { get; set; }

    }
    public class ClientUpdateDto : ClientDto
    {
        public int id { get; set; }
    }
}
