using APIProcedimientos;
using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using System.Threading.Tasks;

namespace API.Controllers.Abastecimiento
{
    public class SizeController : BaseAdminController
    {
        private readonly IServiceData _serviceData;
        public string SPName;
        public string TypeSP;

        public SizeController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_Catalogo";
            TypeSP = "SPcatalogo";
        }

        [Authorize]
        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] SizeDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "size.create", "CT_Size", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]
        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] SizeUpdateDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "size.edit", "CT_Size", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]
        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] PaginaSearchDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "size.list", "CT_Size", HttpContext, TypeSP);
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
            
            var result = await _serviceData.SPServices(itemParse, SPName, "size.delete", "CT_Size", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "size.get", "CT_Size", HttpContext, TypeSP);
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
