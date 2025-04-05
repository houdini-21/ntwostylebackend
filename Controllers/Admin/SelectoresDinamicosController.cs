using API.Controllers;
using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace APIProcedimientos.Controllers.Admin
{
    public class SelectoresDinamicosController : BaseAdminController
    {
        private readonly IServiceData _servicedata;
        private string SPName;
        private string TypeSP;

        public SelectoresDinamicosController(IServiceData servicedata)
        {
            _servicedata = servicedata;
            SPName = "SP_SelectDinamicoBusqueda";
            TypeSP = "SPdinamicSelect";
        }

        [Authorize]
        [HttpGet("search")]
        public async Task<IActionResult> SearchSelectorDinamico([FromQuery] SelectDinamicoBusqueda payload)
        {
            var result = await _servicedata.SPServices(payload, SPName, "empty", "", HttpContext, TypeSP);
            
            if(result == null)
            {
                return Unauthorized();
            }
            else
            {
                return Ok(result);
            }
        }

    }
}
