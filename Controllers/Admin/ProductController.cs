using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Reports;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Formatters.Xml;
using QuestPDF.Fluent;
using System.Text.Json;


namespace APIProcedimientos.Controllers.Admin
{
    public class ProductController : BaseInventoryController
    {
        private readonly IServiceData _serviceData;
        private string SPName;
        private string TypeSP;

        public ProductController(IServiceData serviceData)
        {
            _serviceData = serviceData;
            SPName = "SP_Product";
            TypeSP = "SPServices";
        }

        [Authorize]
        [HttpPost("create")]
        public async Task<IActionResult> Create([FromForm] ProductDto payload)
        {
            // Validar si no se envió archivo
            if (payload.image_path == null)
            {
                return Ok("{\"error\":1,\"message\":\"Debe adjuntar una imagen.\",\"result\":null}");
            }

            // Extensiones permitidas
            string[] extensionesPermitidas = { ".jpg", ".jpeg", ".png", ".webp", ".heic" };

            // Obtener la extensión real en minúsculas
            string extension = Path.GetExtension(payload.image_path.FileName).ToLowerInvariant();

            if (!extensionesPermitidas.Contains(extension))
            {
                return Ok("{\"error\":1,\"message\":\"Formato no permitido. Solo se aceptan .jpg, .jpeg, .png, .webp o .heic.\",\"result\":null}");
            }

            // Definir la carpeta de uploads (fuera de bin)
            string path = Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "uploads", "products");
            path = Path.GetFullPath(path);

            if (!Directory.Exists(path))
            {
                Directory.CreateDirectory(path);
            }

            // Crear un nombre único
            string safeFileName = payload.image_path.FileName.Replace(" ", "-");
            string uniqueFileName = $"{Guid.NewGuid()}_{safeFileName}";
            string filePath = Path.Combine(path, uniqueFileName);

            // Guardar archivo
            using (var fileStream = new FileStream(filePath, FileMode.Create))
            {
                await payload.image_path.CopyToAsync(fileStream);
            }

            // Guardar la ruta relativa (para base de datos o PDF)
            payload.image_path = null;
            string relativePath = Path.Combine("uploads", "products", uniqueFileName);
            payload.path = relativePath.Replace("\\", "/");

            var result = await _serviceData.SPServices(payload, SPName, "product.create", "Product", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();

            return Ok(result);
        }

        [Authorize]

        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromForm] UpdateProductDto payload)
        {
            // Extensiones permitidas
            string[] extensionesPermitidas = { ".jpg", ".jpeg", ".png", ".webp", ".heic" };

            // Verificar si se envió un archivo y validar su formato
            if (payload.image_path != null && payload.image_path.Length > 0)
            {
                string extension = Path.GetExtension(payload.image_path.FileName).ToLowerInvariant();

                if (!extensionesPermitidas.Contains(extension))
                {
                    return Ok("{\"error\":1,\"message\":\"Formato no permitido. Solo se aceptan .jpg, .jpeg, .png, .webp o .heic.\",\"result\":null}");
                }
            }

            // Definir ruta de uploads fuera del bin
            string path = Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "uploads", "products");
            path = Path.GetFullPath(path);

            if (!Directory.Exists(path))
            {
                Directory.CreateDirectory(path);
            }

            // Si se envió nueva imagen
            if (payload.image_path != null && payload.image_path.Length > 0)
            {
                // Eliminar imagen anterior si existe
                if (!string.IsNullOrEmpty(payload.path))
                {
                    string oldImagePath = Path.Combine(AppContext.BaseDirectory, "..", "..", "..", payload.path);
                    oldImagePath = Path.GetFullPath(oldImagePath);

                    if (System.IO.File.Exists(oldImagePath))
                    {
                        System.IO.File.Delete(oldImagePath);
                    }
                }

                // Guardar nueva imagen
                string safeFileName = payload.image_path.FileName.Replace(" ", "-");
                string uniqueFileName = $"{Guid.NewGuid()}_{safeFileName}";
                string filePath = Path.Combine(path, uniqueFileName);

                using (var fileStream = new FileStream(filePath, FileMode.Create))
                {
                    await payload.image_path.CopyToAsync(fileStream);
                }

                // Actualizar ruta relativa
                payload.image_path = null;
                string relativePath = Path.Combine("uploads", "products", uniqueFileName);
                payload.path = relativePath.Replace("\\", "/");
            }

            var result = await _serviceData.SPServices(payload, SPName, "product.edit", "Product", HttpContext, TypeSP);

            if (result == null)
                return Unauthorized();

            return Ok(result);
        }

        [Authorize]

        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] ProductoList payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "product.list", "Product", HttpContext, TypeSP);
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

        [HttpPost("changeStatus")]
        public async Task<IActionResult> ChangeStatus([FromBody] ChangeStatus payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "product.status", "Product", HttpContext, TypeSP);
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
            var result = await _serviceData.SPServices(itemParse, SPName, "product.get", "Product", HttpContext, TypeSP);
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
        [HttpGet("export-pdf")]
        public async Task<IActionResult> ExportToPdf([FromQuery] ProductoList payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "product.list", "Product", HttpContext, TypeSP);

            if (result == null)
                return Unauthorized();

            var json = result.ToString();

            var wrapper = JsonSerializer.Deserialize<ProductListResultWrapper>(json, new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            });

            var productos = wrapper?.Result ?? new List<ProductoReport>();

            // ✅ Ruta más limpia en Docker
            string rutaBase = Path.Combine(AppContext.BaseDirectory, "uploads", "products");
            rutaBase = Path.GetFullPath(rutaBase);

            byte[] pdfBytes;
            // ✅ using para liberar el documento de memoria al terminar
            using (var documento = new ReporteInventarioPdf(productos, rutaBase))
            {
                pdfBytes = documento.GeneratePdf();
            }

            //return File(pdfBytes, "application/pdf", "reporte_inventario.pdf");
            //var documento = new ReporteInventarioPdf(productos, rutaBase);
            //QuestPDF.Settings.License = QuestPDF.Infrastructure.LicenseType.Community;
            //var pdfBytes = documento.GeneratePdf();

            return File(pdfBytes, "application/pdf", "reporte_inventario.pdf");
        }

        [Authorize]
        [HttpGet("export-client-pdf")]
        public async Task<IActionResult> ExportToPdfClient([FromQuery] ProductoList payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "product.list", "Product", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();

            var json = result.ToString();
            var wrapper = JsonSerializer.Deserialize<ProductListResultWrapper>(json, new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            });

            var productos = wrapper?.Result ?? new List<ProductoReport>();

            // ✅ Ruta más limpia en Docker
            string rutaBase = Path.Combine(AppContext.BaseDirectory, "uploads", "products");
            rutaBase = Path.GetFullPath(rutaBase);

            byte[] pdfBytes;
            // ✅ using para liberar el documento de memoria al terminar
            using (var documento = new ReporteInventarioPdfCliente(productos, rutaBase))
            {
                pdfBytes = documento.GeneratePdf();
            }

            return File(pdfBytes, "application/pdf", "reporte_inventario.pdf");
        }

        [Authorize]
        [HttpGet("factura-pdf")]
        public async Task<IActionResult> ExportFacturaPdf(int id)
        {
            var itemParse = new ItemId();
            itemParse.id = id;

            var result = await _serviceData.SPServices(itemParse, SPName, "factura.detalle", "Product", HttpContext, TypeSP);

            if (result == null)
                return Unauthorized();

            var json = result.ToString();

            var wrapper = JsonSerializer.Deserialize<facturaResponse>(json, new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            });

            var factura = wrapper?.Result;

            if (factura == null)
                return NotFound("Factura no encontrada");

            QuestPDF.Settings.License = QuestPDF.Infrastructure.LicenseType.Community;

            var documento = new FacturaPdf(factura);
            var pdfBytes = documento.GeneratePdf();

            return File(pdfBytes, "application/pdf", $"factura_{factura.venta_id}.pdf");
        }

    }
}
