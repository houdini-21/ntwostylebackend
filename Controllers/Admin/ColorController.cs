using API.Controllers;
using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace APIProcedimientos.Controllers.Admin
{
    public class ColorController : BaseAdminController
    {
        public readonly IServiceData _serviceData;
        public string SPName;
        public string TypeSP;
        public ColorController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_Catalogo";
            TypeSP = "SPcatalogo";
        }
        [Authorize]
        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] ColorDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "color.create", "CT_Color", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]
        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] ColorUpdateDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "color.edit", "CT_Color", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]
        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] PaginaSearchDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "color.list", "CT_Color", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "color.delete", "CT_Color", HttpContext, TypeSP);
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
        public async Task<IActionResult> Get(int id)
        {
            var itemParse = new ItemId();
            itemParse.id = id; 

            var result = await _serviceData.SPServices(itemParse, SPName, "color.get", "CT_Color", HttpContext, TypeSP);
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
