using API.Controllers;
using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace APIProcedimientos.Controllers.Admin
{
    public class ProductStatusController : BaseAdminController
    {
        public readonly IServiceData _serviceData;
        public string SPName;
        public string TypeSP;

        public ProductStatusController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_Catalogo";
            TypeSP = "SPservices";
        }
        [Authorize]

        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] ProductStatusDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "productStatus.create", "CT_ProductStatus", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]

        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] ProductStatusUpdateDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "productStatus.edit", "CT_ProductStatus", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]

        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] PaginaSearchDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "productStatus.list", "CT_ProductStatus", HttpContext, TypeSP);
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
            var result = await _serviceData.SPServices(itemParse, SPName, "productStatus.delete", "CT_ProductStatus", HttpContext, TypeSP);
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
            var result = await _serviceData.SPServices(itemParse, SPName, "productStatus.get", "CT_ProductStatus", HttpContext, TypeSP);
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
