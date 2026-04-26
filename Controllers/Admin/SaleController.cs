using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace APIProcedimientos.Controllers.Admin
{
    public class SaleController : BaseInventoryController
    {
        private readonly IServiceData _serviceData;
        private string SPName;
        private string TypeSP;

        public SaleController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_Sale";
            TypeSP = "SPservices";
        }

        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] SaleDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "sale.create", "", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]

        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] SaleDtoUpdate payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "sale.edit", "", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]

        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] PaginaSearchDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "sale.list", "", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "sale.delete", "", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "sale.get", "Sale", HttpContext, TypeSP);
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
        [HttpPost("return")]
        public async Task<IActionResult> SaleReturn([FromBody] SaleReturnDto payload)
        {
            var result = await _serviceData.SPServices(
                payload,
                SPName,
                "sale.return",
                "CT_Sale",
                HttpContext,
                TypeSP
            );

            if (result == null) return Unauthorized();
            return Ok(result);
        }
    }
}
