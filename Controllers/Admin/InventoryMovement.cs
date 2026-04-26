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
            var result = await _serviceData.SPServices(payload, SPName, "inventorymovement.create", "", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]
        [HttpPost("update")]
        public async Task<IActionResult> Edit([FromBody] InventoryMovementUpdateDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "inventorymovement.edit", "", HttpContext, TypeSP);
            if (result == null)
                return Unauthorized();
            else
                return Ok(result);
        }
        [Authorize]
        [HttpGet("list")]
        public async Task<IActionResult> GetAll([FromQuery] ListInventoryMovement payload)
        {
            var result = await _serviceData.SPServices(payload, SPName, "inventorymovement.list", "", HttpContext, TypeSP);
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

            var result = await _serviceData.SPServices(itemParse, SPName, "inventorymovement.get", "", HttpContext, TypeSP);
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
            var result = await _serviceData.SPServices(payload, SPName, "inventorymovement.list", "", HttpContext, TypeSP);

            if (result == null)
                return Unauthorized();

            var json = result.ToString();

            // Validar antes de deserializar
            if (string.IsNullOrWhiteSpace(json))
                return Ok(new { error = 1, message = "No hay registros para exportar." });

            InventoryResponse wrapper;
            try
            {
                wrapper = JsonSerializer.Deserialize<InventoryResponse>(json, new JsonSerializerOptions
                {
                    PropertyNameCaseInsensitive = true
                });
            }
            catch (JsonException)
            {
                return BadRequest(new { error = 1, message = "Error al procesar la respuesta del servidor." });
            }

            // Validar que haya movimientos
            if (wrapper?.Result == null || !wrapper.Result.Any())
                return Ok(new { error = 1, message = "No hay registros para el filtro seleccionado." });

            QuestPDF.Settings.License = QuestPDF.Infrastructure.LicenseType.Community;
            var documento = new InventoryReport(wrapper);
            var pdfBytes = documento.GeneratePdf();

            return File(pdfBytes, "application/pdf", "reporte_inventario.pdf");
        }

        [Authorize]
        [HttpGet("export-averia-pdf")]
        public async Task<IActionResult> ExportAveriaToPdf([FromQuery] ListAdjustmentPayload payload)
        {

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
        [Authorize]
        [HttpGet("listAdjustments")]
        public async Task<IActionResult> GetAll([FromQuery] ListInventoryAdjustmentDto payload)
        {
            var result = await _serviceData.SPServices(payload, SPNameAdjustment, "adjustment.list", "", HttpContext, TypeSP);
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
        [HttpPost("adjustment")]
        public async Task<IActionResult> CreateAdjustment([FromBody] InventoryAdjustmentDto payload)
        {
            var result = await _serviceData.SPServices(
                payload,
                SPNameAdjustment,
                "adjustment.create",
                "",
                HttpContext,
                TypeSP
            );
            if (result == null) return Unauthorized();
            return Ok(result);
        }
        [Authorize]
        [HttpGet("adjustment/{id}")]
        public async Task<IActionResult> GetAdjustment(int id)
        {
            var itemParse = new GetInventoryAdjustmentDto { adjustmentId = id };

            var result = await _serviceData.SPServices(
                itemParse,
                SPNameAdjustment,
                "adjustment.get",
                "",
                HttpContext,
                TypeSP
            );
            if (result == null) return Unauthorized();
            return Ok(result);
        }

    }
}
