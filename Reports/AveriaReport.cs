using APIProcedimientos.Dtos.Request;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;
using System.Globalization;

public class AveriaReport : IDocument
{
    private readonly List<AjusteAveriaDto> _ajustes;
    private readonly string _baseRutaImagen;
    private static readonly CultureInfo _culturaEs = new CultureInfo("es-ES");

    private const string ColorPrimario = "#1F2937";
    private const string ColorAlerta = "#DC2626"; // rojo — avería
    private const string ColorAmarillo = "#D97706";
    private const string ColorAcento = "#059669";
    private const string ColorFondoClaro = "#F8FAFC";
    private const string ColorBorde = "#E2E8F0";
    private const string ColorTextoSuave = "#6B7280";

    public AveriaReport(List<AjusteAveriaDto> ajustes, string baseRutaImagen)
    {
        _ajustes = ajustes;
        _baseRutaImagen = baseRutaImagen;
    }

    public DocumentMetadata GetMetadata() => DocumentMetadata.Default;

    public void Compose(IDocumentContainer container)
    {
        // ── Cálculos dashboard ────────────────────────────────────
        var totalUnidadesAveriadas = _ajustes.Sum(a => a.CantidadAjustada);
        var totalProductosAfectados = _ajustes.Select(a => a.ProductId).Distinct().Count();
        var totalAjustes = _ajustes.Count;
        // Stock averiado acumulado por producto (último valor por producto)
        var stockAveriadoTotal = _ajustes
            .GroupBy(a => a.ProductId)
            .Sum(g => g.Max(a => a.StockAveriado));

        container.Page(page =>
        {
            page.Size(PageSizes.A4);
            page.Margin(36);
            page.DefaultTextStyle(x => x.FontFamily("Arial").FontSize(10).FontColor(ColorPrimario));

            // ── HEADER ────────────────────────────────────────────
            page.Header().Column(col =>
            {
                col.Item().Row(row =>
                {
                    row.RelativeItem().Column(left =>
                    {
                        left.Item()
                            .Text("Reporte de Averías")
                            .Bold().FontSize(22).FontColor(ColorPrimario);

                        left.Item()
                            .Text("Ajustes de Calidad — Uso Interno")
                            .FontSize(11).FontColor(ColorTextoSuave);

                        var fecha = DateTime.Now.ToString("dd 'de' MMMM 'de' yyyy — HH:mm", _culturaEs);
                        left.Item()
                            .Text($"Generado el {fecha}")
                            .FontSize(9).FontColor(ColorTextoSuave);
                    });

                    // Badge total ajustes
                    row.AutoItem().AlignMiddle()
                        .Background(ColorAlerta)
                        .Padding(10)
                        .Column(b =>
                        {
                            b.Item().AlignCenter()
                                .Text(totalAjustes.ToString())
                                .Bold().FontSize(18).FontColor(Colors.White);
                            b.Item().AlignCenter()
                                .Text("ajustes")
                                .FontSize(8).FontColor(Colors.White);
                        });
                });

                col.Item().PaddingTop(8).BorderBottom(3).BorderColor(ColorAlerta);
                col.Item().Height(12);
            });

            page.Content().Column(content =>
            {
                // ── DASHBOARD ─────────────────────────────────────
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

                    DashCard("Total Ajustes", totalAjustes.ToString(), ColorAlerta);
                    DashCard("Unidades Averiadas", totalUnidadesAveriadas.ToString(), ColorAmarillo);
                    DashCard("Productos Afectados", totalProductosAfectados.ToString(), ColorPrimario);
                    DashCard("Stock Averiado Acumulado", stockAveriadoTotal.ToString(), "#7C3AED");
                });

                content.Item().Height(16);

                // ── TARJETAS POR AJUSTE ───────────────────────────
                for (int i = 0; i < _ajustes.Count; i++)
                {
                    var a = _ajustes[i];
                    var bg = i % 2 == 0 ? "#FFFFFF" : ColorFondoClaro;

                    content.Item()
                        .Background(bg)
                        .Border(1).BorderColor(ColorBorde)
                        .Padding(12)
                        .Row(row =>
                        {
                            // ── Imagen ────────────────────────────
                            var rutaCompleta = Path.Combine(
                                _baseRutaImagen,
                                Path.GetFileName(a.ImagePath ?? ""));

                            row.ConstantItem(100).Column(imgCol =>
                            {
                                if (File.Exists(rutaCompleta))
                                {
                                    imgCol.Item()
                                        .Width(90).Height(90)
                                        .Image(Image.FromFile(rutaCompleta))
                                        .FitArea();
                                }
                                else
                                {
                                    imgCol.Item()
                                        .Width(90).Height(90)
                                        .Background("#E5E7EB")
                                        .AlignCenter().AlignMiddle()
                                        .Text("Sin imagen")
                                        .FontSize(8).FontColor(ColorTextoSuave).Italic();
                                }

                                // Badge cantidad ajustada bajo imagen
                                imgCol.Item().PaddingTop(4).AlignCenter()
                                    .Background(ColorAlerta)
                                    .PaddingVertical(2)
                                    .Text($"-{a.CantidadAjustada} uds")
                                    .FontSize(8).Bold().FontColor(Colors.White);
                            });

                            // ── Info ──────────────────────────────
                            row.RelativeItem().PaddingLeft(12).Column(info =>
                            {
                                // Nombre + SKU + ID ajuste
                                info.Item().Row(r =>
                                {
                                    r.RelativeItem()
                                        .Text(a.ProductName)
                                        .Bold().FontSize(13);

                                    r.AutoItem()
                                        .Background(ColorPrimario)
                                        .PaddingHorizontal(6).PaddingVertical(2).PaddingRight(6)
                                        .Text($"SKU: {a.Sku}")
                                        .FontSize(8).FontColor(Colors.White);

                                    r.AutoItem()
                                        .Background(ColorAlerta)
                                        .PaddingHorizontal(6).PaddingVertical(2)
                                        .Text($"Ajuste #{a.AdjustmentId}")
                                        .FontSize(8).FontColor(Colors.White);
                                });

                                // Razón
                                info.Item().PaddingTop(4)
                                    .Text($"Razón: {a.Reason ?? "Sin razón especificada"}")
                                    .FontSize(9).FontColor(ColorTextoSuave).Italic();

                                // Grid de datos
                                info.Item().PaddingTop(8).Table(table =>
                                {
                                    table.ColumnsDefinition(c =>
                                    {
                                        c.RelativeColumn();
                                        c.RelativeColumn();
                                        c.RelativeColumn();
                                    });

                                    void Atributo(string etiqueta, string valor, string colorValor = null)
                                    {
                                        table.Cell().Column(cell =>
                                        {
                                            cell.Item()
                                                .Text(etiqueta)
                                                .FontSize(7).FontColor(ColorTextoSuave);
                                            cell.Item()
                                                .Text(valor ?? "—")
                                                .FontSize(9).Bold()
                                                .FontColor(colorValor ?? ColorPrimario);
                                        });
                                    }

                                    Atributo("De estado", a.FromStatus);
                                    Atributo("A estado", a.ToStatus, ColorAlerta);
                                    Atributo("Ajustado por", a.AjustadoPor);
                                    Atributo("Stock activo", a.StockActivo.ToString(), ColorAcento);
                                    Atributo("Stock averiado", a.StockAveriado.ToString(), ColorAlerta);
                                    Atributo("Fecha", a.CreatedAt.ToString("dd/MM/yyyy HH:mm"));
                                });
                            });
                        });

                    content.Item().Height(6);
                }
            });

            // ── FOOTER ────────────────────────────────────────────
            page.Footer().BorderTop(1).BorderColor(ColorBorde).PaddingTop(6).Row(row =>
            {
                row.RelativeItem()
                    .Text("Reporte Interno de Averías — NTwoStyle")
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