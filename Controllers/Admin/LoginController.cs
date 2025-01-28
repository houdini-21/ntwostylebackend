using API.Controllers;
using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Helpers;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using Newtonsoft.Json;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;

namespace APIProcedimientos.Controllers.Admin
{

    public class LoginController : BaseAdminController
    {
        private readonly IServiceData _serviceData;
        private readonly JWT _jwt;

        public LoginController(IServiceData iserviceData, IOptions<JWT> jwt)
        {
            _serviceData = iserviceData;
            _jwt = jwt.Value;
        }

        [HttpPost]
        public async Task<IActionResult> Login([FromBody] LoginDto payload)
        {
            var result = await _serviceData.SPServices(payload, "SP_IniciarSesion","","",HttpContext,"");
            try
            {
                var data = JsonConvert.DeserializeObject<dynamic>(result.ToString());

                JwtSecurityToken token = CreateJwtToken(data);
                var validateToken = new JwtSecurityTokenHandler().WriteToken(token);

                data.result.token = validateToken;

                return Ok(data.ToString());
            }
            catch (Exception ex)
            {
                return Ok(result);
            }

        }
        private JwtSecurityToken CreateJwtToken(dynamic response)
        {
            var claims = new[]
            {
               new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
               new Claim("uid", response.result.user_id.ToString())
            };

            var symmetricSecurityKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_jwt.Key));
            var signingCredentials = new SigningCredentials(symmetricSecurityKey, SecurityAlgorithms.HmacSha256);
            var jwtSecurityToken = new JwtSecurityToken(
                issuer: _jwt.Issuer,
                audience: _jwt.Audience,
                claims: claims,
                signingCredentials: signingCredentials);
            return jwtSecurityToken;
        }
    }


}
