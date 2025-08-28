using API.Controllers;
using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace APIProcedimientos.Controllers.Admin
{
    public class ClientController : BaseAdminController
    {
        private readonly IServiceData _serviceData;
        private string SPName;
        private string TypeSP;

        public ClientController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_Client";
            TypeSP = "SPservices";
        }

        [Authorize]
        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] ClientDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "client.create", "Client", HttpContext, TypeSP);
            if (result == null)
            {
                return Unauthorized();
            }
            else
                return Ok(result);

        }

        [Authorize]
        [HttpPost("update")]
        public async Task<IActionResult> Update([FromBody] ClientUpdateDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "client.edit", "Client", HttpContext, TypeSP);
            if (result == null)
            {
                return Unauthorized();
            }
            else
                return Ok(result);
        }

        [Authorize]
        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] PaginaSearchDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "client.list", "Client", HttpContext, TypeSP);
            if (result == null)
            {
                return Unauthorized();
            }
            else
                return Ok(result);
        }

        [Authorize]
        [HttpGet("{id}")]
        public async Task<IActionResult> GetID(int id)
        {
            var itemParse = new ItemId();
            itemParse.id = id;

            var result = await _serviceData.SPServices(itemParse, SPName, "client.get", "Client", HttpContext, TypeSP);
            if (result == null)
            {
                return Unauthorized();
            }
            else
                return Ok(result);


        }

        [Authorize]
        [HttpDelete("delete/{id}")]
        public async Task<IActionResult> Delete(int id)
        {
            var itemParse = new ItemId();
            itemParse.id = id;

            var result = await _serviceData.SPServices(itemParse,SPName,"client.delete","Client",HttpContext,TypeSP);
            if (result == null)
            {
                return Unauthorized();
            }
            else
                return Ok(result);
        }
    }
}
