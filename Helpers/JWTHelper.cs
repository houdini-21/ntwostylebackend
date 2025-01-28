using System.IdentityModel.Tokens.Jwt;

namespace APIProcedimientos.Helpers
{
    public static class JWTHelper
    {
        public static string GetUidFromJwtToken(HttpContext httpContext)
        {
            string authorizationHeader = httpContext.Request.Headers["Authorization"];
            if (!string.IsNullOrEmpty(authorizationHeader) && authorizationHeader.StartsWith("Bearer "))
            {
                string jwtToken = authorizationHeader.Substring(7); // Eliminamos el prefijo "Bearer "

                var tokenHandler = new JwtSecurityTokenHandler();
                var jwtTokenResult = tokenHandler.ReadJwtToken(jwtToken);

                var claims = jwtTokenResult.Claims;

                var uidClaim = claims.FirstOrDefault(c => c.Type == "uid");
                if (uidClaim != null)
                    return uidClaim.Value;
            }

            return null; // Otra opción puede ser lanzar una excepción o devolver un valor predeterminado en caso de que no se encuentre el reclamo "uid"
        }
    }
}
