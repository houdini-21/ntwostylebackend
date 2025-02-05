namespace APIProcedimientos.Services
{
    public interface IServiceData
    {
        Task<dynamic> SPServices(dynamic model, String sp);

        Task<object> SPServices(object payload, string spName, string process, string extraParam, HttpContext context, string typeSP);

    }
}
