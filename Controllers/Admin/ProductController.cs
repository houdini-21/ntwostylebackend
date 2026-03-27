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
            if(payload.image_path == null || Path.GetExtension(payload.image_path.FileName).ToLower() != ".jpg")
            {
                return Ok("{\"error\":1,\"message\":\"Adjunte archivos válidos con extensión .jpg.\",\"result\":null}");
            }
            string path = "uploads/products/";
            string uploadsFolder = Path.Combine(Directory.GetCurrentDirectory(), path);

            if(!Directory.Exists(uploadsFolder))
            {
                Directory.CreateDirectory(uploadsFolder);
            }

            string uniqueFileName = Guid.NewGuid().ToString() + "_" + payload.image_path.FileName;
            string filePath = Path.Combine(uploadsFolder, uniqueFileName);
            using (var fileStream = new FileStream(filePath, FileMode.Create))
            {
                await payload.image_path.CopyToAsync(fileStream);
            }
            payload.image_path = null;
            payload.path = Path.Combine(path, uniqueFileName);

            var result = await _serviceData.SPServices(payload, SPName, "product.create", "Product", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]

        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromForm] UpdateProductDto payload)
        {
            if((payload.image_path != null && Path.GetExtension(payload.image_path.FileName).ToLower() != ".jpg") || (payload.image_path != null && payload.image_path.Length == 0))
            {
                return Ok("{\"error\":1,\"message\":\"Adjunte archivos válidos con extensión .jpg.\",\"result\":null}");
            }
            string path = "uploads/products/";
            string uploadsFolder = Path.Combine(Directory.GetCurrentDirectory(), path);

            if (!Directory.Exists(uploadsFolder))
            {
                Directory.CreateDirectory(uploadsFolder);
            }

            if (payload.image_path != null && payload.image_path.Length != 0)
            {
                // Eliminar imagen antigua si existe
                if (!string.IsNullOrEmpty(payload.path))
                {
                    string oldImagePath = Path.Combine(Directory.GetCurrentDirectory(), payload.path);
                    if (System.IO.File.Exists(oldImagePath))
                    {
                        System.IO.File.Delete(oldImagePath);
                    }
                }

                string uniqueFileName = Guid.NewGuid().ToString() + "_" + payload.image_path.FileName;
                string filePath = Path.Combine(uploadsFolder, uniqueFileName);
                using (var fileStream = new FileStream(filePath, FileMode.Create))
                {
                    await payload.image_path.CopyToAsync(fileStream);
                }

                payload.image_path = null;
                payload.path = Path.Combine(path, uniqueFileName);
            }
            var result = await _serviceData.SPServices(payload, SPName, "product.edit", "Product", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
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

            var productos = wrapper?.Result?.Result ?? new List<ProductoReport>();

            string rutaBase = Path.Combine(Directory.GetCurrentDirectory(), "uploads", "products");

            var documento = new ReporteInventarioPdf(productos, rutaBase);
            QuestPDF.Settings.License = QuestPDF.Infrastructure.LicenseType.Community;
            var pdfBytes = documento.GeneratePdf();

            return File(pdfBytes, "application/pdf", "reporte_inventario.pdf");
        }

        [Authorize]
        [HttpGet("factura-pdf")]
        public async Task<IActionResult> ExportFacturaPdf([FromQuery] FacturaList payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "factura.detalle", "Product", HttpContext, TypeSP);

            if (result == null)
                return Unauthorized();

            var json = result.ToString();

            var wrapper = JsonSerializer.Deserialize<FacturaWrapper>(json, new JsonSerializerOptions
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
