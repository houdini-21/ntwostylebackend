using API.Controllers;
using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace APIProcedimientos.Controllers.Admin
{
    public class ProductTypeController : BaseAdminController
    {
        private readonly IServiceData _serviceData;
        private string SPName;
        private string TypeSP;
        public ProductTypeController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_Catalogo";
            TypeSP = "SPcatalogo";
        }
        [Authorize]
        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] ProductTypeDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "productType.create", "CT_ProductType", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }

        [Authorize]
        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] UpdateProductType payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "productType.edit", "CT_ProductType", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }

        [Authorize]
        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] PaginaSearchDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "productType.list", "CT_ProductType", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "productType.delete", "CT_ProductType", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "productType.get", "CT_ProductType", HttpContext, TypeSP);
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
