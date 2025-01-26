using API.Controllers;
using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace APIProcedimientos.Controllers.Admin
{
    public class RolController : BaseAdminController
    {
        public readonly IServiceData _serviceData;
        public string SPName;
        public string TypeSP;

        public RolController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_Catalogo";
            TypeSP = "SPservices";
        }

        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] RolDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "rol.create", "CT_Rol", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] RolUpdateDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "rol.edit", "CT_Rol", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] PaginaSearchDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "rol.list", "CT_Rol", HttpContext, TypeSP);
            if (result == null)
            {
                return Unauthorized();
            }
            else
            {
                return Ok(result);
            }
        }
        [HttpDelete("delete/{id}")]
        public async Task<IActionResult> Delete(int id)
        {
            var itemParse = new ItemId();
            itemParse.id = id;
            var result = await _serviceData.SPServices(itemParse, SPName, "rol.delete", "CT_Rol", HttpContext, TypeSP);
            if (result == null)
            {
                return Unauthorized();
            }
            else
            {
                return Ok(result);
            }
        }

        [HttpGet("{id}")]
        public async Task<IActionResult> GetId(int id)
        {
            var itemParse = new ItemId();
            itemParse.id = id;

            var result = await _serviceData.SPServices(itemParse, SPName, "rol.get", "CT_Rol", HttpContext, TypeSP);
            if (result == null)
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
