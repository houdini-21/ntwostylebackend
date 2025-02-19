using API.Controllers;
using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace APIProcedimientos.Controllers.Admin
{
    public class ClientTypeController : BaseAdminController
    {
        public readonly IServiceData _serviceData;
        public string SPName;
        public string TypeSP;

        public ClientTypeController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_Catalogo";
            TypeSP = "SPcatalogo";
        }
        [Authorize]

        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] ClientTypeDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "clientType.create", "CT_ClientType", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]

        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] ClientTypeUpdateDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "clientType.edit", "CT_ClientType", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]

        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] PaginaSearchDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "clientType.list", "CT_ClientType", HttpContext, TypeSP);
            if (result == null)
            {
                return Unauthorized();
            }
            else
            {
                return Ok(result);
            }
        }
        [Authorize]

        [HttpDelete("delete/{id}")]
        public async Task<IActionResult> Delete(int id)
        {
            var itemParse = new ItemId();
            itemParse.id = id;

            var result = await _serviceData.SPServices(itemParse, SPName, "clientType.delete", "CT_ClientType", HttpContext, TypeSP);
            if (result == null)
            {
                return Unauthorized();
            }
            else
            {
                return Ok(result);
            }

        }
        [Authorize]

        [HttpGet("{id}")]
        public async Task<IActionResult> GetId(int id)
        {
            var itemParse = new ItemId();
            itemParse.id = id;

            var result = await _serviceData.SPServices(itemParse, SPName, "clientType.get", "CT_ClientType", HttpContext, TypeSP);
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
