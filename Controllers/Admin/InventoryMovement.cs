using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using QuestPDF.Fluent;
using System.Text.Json;

namespace APIProcedimientos.Controllers.Admin
{
    public class InventoryMovement : BaseInventoryController
    {
        private readonly IServiceData _serviceData;
        private readonly IWebHostEnvironment _env;
        private readonly string SPName;
        private readonly string TypeSP;
        private readonly string SPNameAdjustment = "SP_InventoryAdjustment";


        public InventoryMovement(IServiceData serviceData, IWebHostEnvironment env)
        {
            _serviceData = serviceData;
            _env = env;
            SPName = "SP_InventoryMovement";
            TypeSP = "SPservices";
        }

        [Authorize]
        [HttpPost("create")]
        public async Task<IActionResult> Create([FromBody] InventoryMovementDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "inventorymovement.create", "CT_InventoryMovement", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]
        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] InventoryMovementUpdateDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "inventorymovement.edit", "CT_InventoryMovement", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]
        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] ListInventoryMovement payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "inventorymovement.list", "CT_InventoryMovement", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "inventorymovement.get", "CT_InventoryMovement", HttpContext, TypeSP);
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
        [HttpGet("export-inventario-pdf")]
        public async Task<IActionResult> ExportInventarioToPdf([FromQuery] ListInventoryMovement payload)
        {
            // Ejecutar tu SP (ajusta los parámetros a tu servicio real)
            var result = await _serviceData.SPServices(payload, SPName, "inventorymovement.list", "CT_InventoryMovement", HttpContext, TypeSP);

            if (result == null)
                return Unauthorized();

            var json = result.ToString();

            // Deserializar al wrapper de inventario
            var wrapper = JsonSerializer.Deserialize<InventoryResponse>(json, new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            });

            var movimientos = wrapper?.Result;

            // Instanciar tu documento QuestPDF
            var documento = new InventoryReport(wrapper);
            QuestPDF.Settings.License = QuestPDF.Infrastructure.LicenseType.Community;
            var pdfBytes = documento.GeneratePdf();

            return File(pdfBytes, "application/pdf", "reporte_inventario.pdf");
        }

        [Authorize]
        [HttpGet("export-averia-pdf")]
        public async Task<IActionResult> ExportAveriaToPdf([FromQuery] ListAdjustmentPayload payload)
        {
            payload.Reporte = 1;

            // 👇 Usa SPNameAdjustment, no SPName
            var result = await _serviceData.SPServices(payload, SPNameAdjustment, "adjustment.list", null, HttpContext, TypeSP);

            if (result == null)
                return Unauthorized();

            var json = result.ToString();
            using var doc = JsonDocument.Parse(json);
            var root = doc.RootElement;

            // Extraer el array interno
            var resultArray = root
                .GetProperty("result")  // primer nivel
                .GetProperty("result")  // segundo nivel
                .GetRawText();

            var ajustes = JsonSerializer.Deserialize<List<AjusteAveriaDto>>(resultArray, new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            });

            if (ajustes == null || !ajustes.Any())
                return NotFound("No se encontraron ajustes de avería.");

            var baseRutaImagen = Path.Combine(Directory.GetCurrentDirectory(), "uploads", "products");
            var documento = new AveriaReport(ajustes, baseRutaImagen);
            QuestPDF.Settings.License = QuestPDF.Infrastructure.LicenseType.Community;
            var pdfBytes = documento.GeneratePdf();

            return File(pdfBytes, "application/pdf", "reporte_averias.pdf");
        }

    }
}
