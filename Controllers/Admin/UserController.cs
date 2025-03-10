using API.Controllers;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using APIProcedimientos.Dtos.Request;
namespace APIProcedimientos.Controllers.Admin
{
    
    public class UserController : BaseAdminController
    {
        private readonly IServiceData _serviceData;
        private string SPName;
        private string TypeSP;
        
        public UserController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_User";
            TypeSP = "SPservices";
        }

        [Authorize]
        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] UserDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "user.create", "CT_User", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]
        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] UpdateUserDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "user.edit", "CT_User", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]
        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] UsuarioList payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "user.list", "CT_User", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "user.delete", "CT_User", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "user.get", "CT_User", HttpContext, TypeSP);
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
