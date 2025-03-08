using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace API.Controllers
{
    [ApiController]
    [Route("api/admin/[controller]")]
    public class BaseAdminController : ControllerBase
    {
         [HttpGet("hello")]
        public IActionResult GetHelloWorld()
        {
            return Ok("Hello, World!");
        }
    }
}
