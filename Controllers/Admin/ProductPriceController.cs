using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace APIProcedimientos.Controllers.Admin
{
    
    public class ProductPriceController : BaseInventoryController
    {
        private readonly IServiceData _serviceData;
        private readonly string SPName;
        private readonly string TypeSP;
        public ProductPriceController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_ProductPrice";
            TypeSP = "SPcatalogo";
        }

        [Authorize]
        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] ProductPriceDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "productprice.create", "CT_ProductPrice", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]
        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] ProductPriceUpdateDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "productprice.edit", "CT_ProductPrice", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }

        [Authorize]
        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] PaginaSearchDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "productprice.list", "CT_ProductPrice", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "productprice.delete", "CT_ProductPrice", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }

        [Authorize]
        [HttpGet("{id}")]
        public async Task<IActionResult> Get(int id)
        {
            var itemParse = new ItemId();
            itemParse.id = id;

            var result = await _serviceData.SPServices(itemParse, SPName, "productprice.get", "CT_ProductPrice", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
    }
}
