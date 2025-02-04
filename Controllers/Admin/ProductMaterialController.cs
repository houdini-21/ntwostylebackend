using API.Controllers;
using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace APIProcedimientos.Controllers.Admin
{
    public class ProductMaterialController : BaseAdminController
    {
        private readonly IServiceData _serviceData;
        private string SPName;
        private string TypeSP;

        public ProductMaterialController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_Catalogo";
            TypeSP = "SPservices";
        }

        [Authorize]
        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] ProductMaterialDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "productMaterial.create", "CT_ProductMaterial", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }

        [Authorize]
        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] UpdateProductMaterialDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "productMaterial.edit", "CT_ProductMaterial", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }

        [Authorize]
        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] PaginaSearchDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "productMaterial.list", "CT_ProductMaterial", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "productMaterial.delete", "CT_ProductMaterial", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "productMaterial.get", "CT_ProductMaterial", HttpContext, TypeSP);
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
