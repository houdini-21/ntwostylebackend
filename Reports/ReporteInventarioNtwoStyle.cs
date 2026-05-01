using APIProcedimientos.Dtos.Request;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;
using System.Globalization;

public class InventoryReport : IDocument
{
    private readonly InventoryResponse _data;
    private static readonly CultureInfo _cultura = new CultureInfo("en-US");

    // Paleta consistente con los otros reportes
    private const string ColorPrimario = "#1F2937";
    private const string ColorAcento = "#059669"; // verde
    private const string ColorAzul = "#3B82F6";
    private const string ColorAlerta = "#DC2626";
    private const string ColorAmarillo = "#D97706";
    private const string ColorFondoClaro = "#F8FAFC";
    private const string ColorBorde = "#E2E8F0";
    private const string ColorTextoSuave = "#6B7280";

    public InventoryReport(InventoryResponse data) => _data = data;

    public DocumentMetadata GetMetadata() => DocumentMetadata.Default;

    private string Moneda(decimal? valor) =>
        valor.HasValue ? valor.Value.ToString("C2", _cultura) : "N/A";

    public void Compose(IDocumentContainer container)
    {
        // Cálculos para el dashboard
        var ventas = _data.Result.Where(m => m.MovementType?.ToLower().Contains("venta") == true).ToList();
        var ingresos = _data.Result.Where(m => m.MovementType?.ToLower().Contains("ingreso") == true).ToList();

        var totalVentas = ventas.Sum(m => m.TotalVenta ?? 0);
        var totalIngresos = ingresos.Sum(m => m.TotalVenta ?? 0);
        var totalGeneral = _data.Result.FirstOrDefault()?.TotalVentaGeneral ?? 0;
        var totalProductos = _data.Result.SelectMany(m => m.Products ?? new()).Sum(p => p.TotalQuantity);

        container.Page(page =>
        {
            page.Size(PageSizes.A4);
            page.Margin(36);
            page.DefaultTextStyle(x => x.FontFamily("Arial").FontSize(10).FontColor(ColorPrimario));

            // ── HEADER ────────────────────────────────────────────────
            page.Header().Column(col =>
            {
                col.Item().Row(row =>
                {
                    row.RelativeItem().Column(left =>
                    {
                        left.Item()
                            .Text("Reporte de Inventario")
                            .Bold().FontSize(22).FontColor(ColorPrimario);

                        // Subtítulo dinámico según qué hay
                        var tipo = ventas.Any() && ingresos.Any() ? "Ingresos y Ventas"
                                 : ventas.Any() ? "Ventas"
                                 : "Ingresos";

                        left.Item()
                            .Text(tipo)
                            .FontSize(11).FontColor(ColorTextoSuave);

                        var fecha = DateTime.Now.ToString("dd 'de' MMMM 'de' yyyy — HH:mm", new CultureInfo("es-ES"));
                        left.Item()
                            .Text($"Generado el {fecha}")
                            .FontSize(9).FontColor(ColorTextoSuave);
                    });

                    // Badge movimientos totales
                    row.AutoItem().AlignMiddle()
                        .Background(ColorPrimario)
                        .Padding(10)
                        .Column(b =>
                        {
                            b.Item().AlignCenter()
                                .Text(_data.Result.Count.ToString())
                                .Bold().FontSize(18).FontColor(Colors.White);
                            b.Item().AlignCenter()
                                .Text("movimientos")
                                .FontSize(8).FontColor(Colors.White);
                        });
                });

                col.Item().PaddingTop(8).BorderBottom(3).BorderColor(ColorAcento);
                col.Item().Height(12);
            });

            page.Content().Column(content =>
            {
                // ── DASHBOARD ─────────────────────────────────────────
                content.Item().Table(dash =>
                {
                    dash.ColumnsDefinition(c =>
                    {
                        c.RelativeColumn();
                        c.RelativeColumn();
                        c.RelativeColumn();
                        c.RelativeColumn();
                    });

                    void DashCard(string etiqueta, string valor, string bg)
                    {
                        dash.Cell()
                            .Background(bg)
                            .Padding(12).Padding(3)
                            .Column(card =>
                            {
                                card.Item().AlignCenter()
                                    .Text(valor)
                                    .Bold().FontSize(14).FontColor(Colors.White);
                                card.Item().AlignCenter()
                                    .Text(etiqueta)
                                    .FontSize(8).FontColor(Colors.White);
                            });
                    }

                    DashCard("Total General", Moneda(totalGeneral), ColorPrimario);
                    DashCard("Total Ventas", Moneda(totalVentas), ColorAcento);
                    DashCard("Total Ingresos", Moneda(totalIngresos), ColorAzul);
                    DashCard("Unidades movidas", totalProductos.ToString(), ColorAmarillo);
                });

                content.Item().Height(16);

                // ── MOVIMIENTOS ───────────────────────────────────────
                for (int i = 0; i < _data.Result.Count; i++)
                {
                    var mov = _data.Result[i];
                    var bg = i % 2 == 0 ? "#FFFFFF" : ColorFondoClaro;
                    var esVenta = mov.MovementType?.ToLower().Contains("venta") == true;
                    var colorTipo = esVenta ? ColorAcento : ColorAzul;

                    content.Item()
                        .Background(bg)
                        .Border(1).BorderColor(ColorBorde)
                        .Padding(12)
                        .Column(movCol =>
                        {
                            // Fila superior: ID, tipo, fecha, total
                            movCol.Item().Row(r =>
                            {
                                // ID + tipo
                                r.AutoItem()
                                    .Background(colorTipo)
                                    .PaddingHorizontal(8).PaddingVertical(3).PaddingRight(8)
                                    .Text($"#{mov.Id}  {mov.MovementType?.ToUpper()}")
                                    .Bold().FontSize(9).FontColor(Colors.White);

                                r.RelativeItem().PaddingLeft(8).AlignMiddle()
                                    .Text($"{mov.MovementDate:dd/MM/yyyy  HH:mm}")
                                    .FontSize(9).FontColor(ColorTextoSuave);

                                r.AutoItem().PaddingLeft(6)
                                    .Background(ColorFondoClaro)
                                    .Border(1).BorderColor(ColorBorde)
                                    .PaddingHorizontal(6).PaddingVertical(3)
                                    .Text($"👤 {mov.usuario ?? "Sin usuario"}")
                                    .FontSize(9).FontColor(ColorPrimario);
                                // Total venta
                                if (mov.TotalVenta.HasValue)
                                {
                                    r.AutoItem()
                                        .Background(ColorPrimario)
                                        .PaddingHorizontal(8).PaddingVertical(3)
                                        .Text(Moneda(mov.TotalVenta))
                                        .Bold().FontSize(10).FontColor(Colors.White);
                                }
                            });

                            // Observación
                            if (!string.IsNullOrWhiteSpace(mov.Observation))
                            {
                                movCol.Item().PaddingTop(6)
                                    .Text($"Observación: {mov.Observation}")
                                    .FontSize(9).FontColor(ColorTextoSuave).Italic();
                            }

                            // Tabla de productos
                            if (mov.Products != null && mov.Products.Count > 0)
                            {
                                movCol.Item().PaddingTop(8).Table(table =>
                                {
                                    table.ColumnsDefinition(columns =>
                                    {
                                        columns.RelativeColumn(3); // Producto
                                        columns.RelativeColumn(4); // Descripción
                                        columns.RelativeColumn(2); // Estado
                                        columns.RelativeColumn(1); // Qty
                                        columns.RelativeColumn(2); // Precio
                                    });

                                    // Header tabla
                                    table.Header(header =>
                                    {
                                        void ColHeader(string texto, bool derecha = false)
                                        {
                                            var cell = header.Cell()
                                                .Background(ColorPrimario)
                                                .PaddingVertical(5).PaddingHorizontal(5);

                                            if (derecha)
                                                cell.AlignRight().Text(texto).Bold().FontSize(9).FontColor(Colors.White);
                                            else
                                                cell.Text(texto).Bold().FontSize(9).FontColor(Colors.White);
                                        }

                                        ColHeader("Producto");
                                        ColHeader("Descripción");
                                        ColHeader("Estado");
                                        ColHeader("Cant.", true);
                                        ColHeader("Precio Total", true);
                                    });

                                    // Filas productos
                                    bool par = false;
                                    foreach (var prod in mov.Products)
                                    {
                                        var rowBg = par ? "#F1F5F9" : "#FFFFFF";
                                        par = !par;

                                        table.Cell().Background(rowBg).PaddingVertical(5).PaddingHorizontal(5)
                                            .Text(prod.sku).FontSize(9);

                                        table.Cell().Background(rowBg).PaddingVertical(5).PaddingHorizontal(5)
                                            .Text(prod.ProductDescription).FontSize(9).FontColor(ColorTextoSuave);

                                        table.Cell().Background(rowBg).PaddingVertical(5).PaddingHorizontal(5)
                                            .Text(prod.ProductStatus).FontSize(9);

                                        table.Cell().Background(rowBg).PaddingVertical(5).PaddingHorizontal(5)
                                            .AlignRight().Text(prod.TotalQuantity.ToString()).FontSize(9);

                                        table.Cell().Background(rowBg).PaddingVertical(5).PaddingHorizontal(5)
                                            .AlignRight().Text(Moneda(prod.TotalPrice)).FontSize(9).Bold();
                                    }
                                });
                            }
                            else
                            {
                                movCol.Item().PaddingTop(6)
                                    .Text("Sin productos asociados")
                                    .FontSize(9).FontColor(ColorTextoSuave).Italic();
                            }
                        });

                    content.Item().Height(6);
                }
            });

            // ── FOOTER ────────────────────────────────────────────────
            page.Footer().BorderTop(1).BorderColor(ColorBorde).PaddingTop(6).Row(row =>
            {
                row.RelativeItem()
                    .Text("Reporte Interno — NTwoStyle")
                    .FontSize(8).FontColor(ColorTextoSuave);

                row.AutoItem().Text(x =>
                {
                    x.Span("Página ").FontSize(8).FontColor(ColorTextoSuave);
                    x.CurrentPageNumber().FontSize(8).FontColor(ColorTextoSuave);
                    x.Span(" de ").FontSize(8).FontColor(ColorTextoSuave);
                    x.TotalPages().FontSize(8).FontColor(ColorTextoSuave);
                });
            });
        });
    }
}