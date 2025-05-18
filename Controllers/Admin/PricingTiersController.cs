using API.Controllers;
using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace APIProcedimientos.Controllers.Admin
{
    
    public class PricingTiersController : BaseAdminController
    {
        private IServiceData _serviceData;
        private string SPName;
        private string TypeSP;

        public PricingTiersController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_PricingTiers";
            TypeSP = "SPservices";
        }

        [Authorize]
        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] PricingTiersDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "pricingTiers.create", "", HttpContext, TypeSP);

            if (result == null)
            {
                return Unauthorized();
            }
            else
                return Ok(result);
        }

        [Authorize]
        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] PricingTiersDtoUpdate payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "pricingTiers.edit", "", HttpContext, TypeSP);

            if (result == null)
            {
                return Unauthorized();
            }
            else
                return Ok(result);
        }

        [Authorize]
        [HttpPost("list")]
        public async Task<IActionResult> GetAll([FromQuery] PaginaSearchDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "pricingTiers.list", "", HttpContext, TypeSP);

            if (result == null)
            {
                return Unauthorized();
            }
            else
                return Ok(result);
        }

        [Authorize]
        [HttpPost("{id}")]
        public async Task<IActionResult> GetID(int id)
        {
            var itemParse = new ItemId();
            itemParse.id = id;

            var result = await _serviceData.SPServices(itemParse, SPName, "pricingTiers.get", "", HttpContext, TypeSP);

            if (result == null)
            {
                return Unauthorized();
            }
            else
                return Ok(result);
        }


        [Authorize]
        [HttpPost("delete/{id}")]
        public async Task<IActionResult> Delete(int id)
        {
            var itemParse = new ItemId();
            itemParse.id = id;

            var result = await _serviceData.SPServices(itemParse, SPName, "pricingTiers.delete", "", HttpContext, TypeSP);

            if (result == null)
            {
                return Unauthorized();
            }
            else
                return Ok(result);
        }
    }
}
