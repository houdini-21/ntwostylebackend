using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Reports;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;
using System.Globalization;

public class ReporteInventarioPdf : IDocument, IDisposable
{
    private readonly List<ProductoReport> _productos;
    private readonly string _baseRutaImagen;
    private static readonly CultureInfo _cultura = new CultureInfo("en-US");

    // Paleta
    private const string ColorPrimario = "#1F2937";
    private const string ColorAcento = "#059669";   // verde — uso interno
    private const string ColorAlerta = "#DC2626";   // rojo — inactivo
    private const string ColorFondoClaro = "#F8FAFC";
    private const string ColorBorde = "#E2E8F0";
    private const string ColorTextoSuave = "#6B7280";

    public ReporteInventarioPdf(List<ProductoReport> productos, string baseRutaImagen)
    {
        _productos = productos;
        _baseRutaImagen = baseRutaImagen;
    }

    public DocumentMetadata GetMetadata() => DocumentMetadata.Default;
    
    public void Dispose() { }
    public void Compose(IDocumentContainer container)
    {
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
                            .Text("Reporte Interno de Inventario")
                            .Bold().FontSize(22).FontColor(ColorPrimario);

                        var fecha = DateTime.Now.ToString("dd 'de' MMMM 'de' yyyy", new CultureInfo("es-ES"));
                        left.Item()
                            .Text($"Generado el {fecha}")
                            .FontSize(9).FontColor(ColorTextoSuave);
                    });

                    // Badges resumen
                    row.AutoItem().AlignMiddle().Row(badges =>
                    {
                        // Total productos
                        badges.AutoItem()
                            .Background(ColorPrimario)
                            .Padding(10).PaddingRight(6)
                            .Column(b =>
                            {
                                b.Item().AlignCenter()
                                    .Text(_productos.Count.ToString())
                                    .Bold().FontSize(16).FontColor(Colors.White);
                                b.Item().AlignCenter()
                                    .Text("total")
                                    .FontSize(8).FontColor(Colors.White);
                            });

                        // Activos
                        var activos = _productos.Count(p => p.Status);
                        badges.AutoItem()
                            .Background(ColorAcento)
                            .Padding(10).PaddingRight(6)
                            .Column(b =>
                            {
                                b.Item().AlignCenter()
                                    .Text(activos.ToString())
                                    .Bold().FontSize(16).FontColor(Colors.White);
                                b.Item().AlignCenter()
                                    .Text("activos")
                                    .FontSize(8).FontColor(Colors.White);
                            });

                        // Inactivos
                        // var inactivos = _productos.Count(p => !p.Status);
                        // badges.AutoItem()
                        //     .Background(ColorAlerta)
                        //     .Padding(10)
                        //     .Column(b =>
                        //     {
                        //         b.Item().AlignCenter()
                        //             .Text(inactivos.ToString())
                        //             .Bold().FontSize(16).FontColor(Colors.White);
                        //         b.Item().AlignCenter()
                        //             .Text("inactivos")
                        //             .FontSize(8).FontColor(Colors.White);
                        //     });
                    });
                });

                col.Item().PaddingTop(8).BorderBottom(3).BorderColor(ColorAcento);
                col.Item().Height(12);
            });

            // ── CONTENT ───────────────────────────────────────────────
            page.Content().Column(col =>
            {
                for (int i = 0; i < _productos.Count; i++)
                {
                    var p = _productos[i];
                    var bg = i % 2 == 0 ? "#FFFFFF" : ColorFondoClaro;
                    var estadoColor = p.Status ? ColorAcento : ColorAlerta;
                    var estadoTexto = p.Status ? "ACTIVO" : "INACTIVO";

                    col.Item()
                        .Background(bg)
                        .Border(1).BorderColor(ColorBorde)
                        .Padding(12)
                        .Row(row =>
                        {
                            // ── Imagen ───────────────────────────────
                            var rutaCompleta = Path.Combine(
                                _baseRutaImagen,
                                Path.GetFileName(p.Path ?? ""));

                            row.ConstantItem(100).Column(imgCol =>
                            {
                                var imgBytes = PdfImageHelper.LoadResized(rutaCompleta);
                                if (imgBytes != null)
                                {
                                    imgCol.Item()
                                        .Width(90).Height(90)
                                        .Image(imgBytes)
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

                                // Stock bajo la imagen
                                imgCol.Item().PaddingTop(4).AlignCenter()
                                    .Background(ColorPrimario)
                                    .PaddingVertical(2)
                                    .Text($"Stock: {p.Stock}")
                                    .FontSize(8).Bold().FontColor(Colors.White);
                            });

                            // ── Info ─────────────────────────────────
                            row.RelativeItem().PaddingLeft(12).Column(info =>
                            {
                                // Nombre + badges SKU y Estado
                                info.Item().Row(r =>
                                {
                                    r.RelativeItem()
                                        .Text(p.Name)
                                        .Bold().FontSize(13);

                                    r.AutoItem()
                                        .Background(ColorPrimario)
                                        .PaddingHorizontal(6).PaddingVertical(2).PaddingRight(4)
                                        .Text($"SKU: {p.Sku}")
                                        .FontSize(8).FontColor(Colors.White);

                                    r.AutoItem()
                                        .Background(estadoColor)
                                        .PaddingHorizontal(6).PaddingVertical(2)
                                        .Text(estadoTexto)
                                        .FontSize(8).FontColor(Colors.White);
                                });

                                info.Item().PaddingTop(4)
                                    .Text(p.Description ?? "Sin descripción")
                                    .FontSize(9).FontColor(ColorTextoSuave);

                                // Grid atributos — 3 columnas
                                info.Item().PaddingTop(8).Table(table =>
                                {
                                    table.ColumnsDefinition(c =>
                                    {
                                        c.RelativeColumn();
                                        c.RelativeColumn();
                                        c.RelativeColumn();
                                    });

                                    void Atributo(string etiqueta, string valor)
                                    {
                                        table.Cell().Column(cell =>
                                        {
                                            cell.Item()
                                                .Text(etiqueta)
                                                .FontSize(7).FontColor(ColorTextoSuave);
                                            cell.Item()
                                                .Text(valor ?? "—")
                                                .FontSize(9).Bold();
                                        });
                                    }

                                    Atributo("Marca", p.Brand);
                                    Atributo("Tipo", p.ProductType);
                                    Atributo("Material", p.ProductMaterial);
                                    Atributo("Color", p.Color);
                                    Atributo("Talla", p.Size);
                                    Atributo("Estado", estadoTexto);
                                });
                            });
                        });

                    col.Item().Height(6);
                }
            });

            // ── FOOTER ────────────────────────────────────────────────
            page.Footer().BorderTop(1).BorderColor(ColorBorde).PaddingTop(6).Row(row =>
            {
                row.RelativeItem()
                    .Text("Reporte Interno — NTwoStyle")
                    .FontSize(8).FontColor(ColorTextoSuave);

                row.AutoItem()
                    .Text(x =>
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