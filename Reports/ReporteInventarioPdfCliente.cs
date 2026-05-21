using APIProcedimientos.Dtos.Request;
using APIProcedimientos.Reports;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;
using System.Globalization;

public class ReporteInventarioPdfCliente : IDocument, IDisposable
{
    private readonly List<ProductoReport> _productos;
    private readonly string _baseRutaImagen;
    private static readonly CultureInfo _cultura = new CultureInfo("en-US");

    // Paleta de colores
    private const string ColorPrimario = "#1F2937";
    private const string ColorAcento = "#3B82F6";
    private const string ColorFondoClaro = "#F8FAFC";
    private const string ColorBorde = "#E2E8F0";
    private const string ColorTextoSuave = "#6B7280";

    public ReporteInventarioPdfCliente(List<ProductoReport> productos, string baseRutaImagen)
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
                    // Título izquierda
                    row.RelativeItem().Column(left =>
                    {
                        left.Item()
                            .Text("Catálogo de Inventario")
                            .Bold().FontSize(22).FontColor(ColorPrimario);

                        var fechaFormateada = DateTime.Now.ToString("dd 'de' MMMM 'de' yyyy", new System.Globalization.CultureInfo("es-ES"));
                        left.Item()
                            .Text($"Generado el {fechaFormateada}")
                            .FontSize(9).FontColor(ColorTextoSuave);
                    });

                    // Badge total productos
                    row.AutoItem().AlignMiddle().Column(right =>
                    {
                        right.Item()
                            .Background(ColorAcento)
                            .Padding(10)
                            .Column(badge =>
                            {
                                badge.Item()
                                    .AlignCenter()
                                    .Text(_productos.Count.ToString())
                                    .Bold().FontSize(18).FontColor(Colors.White);

                                badge.Item()
                                    .AlignCenter()
                                    .Text("productos")
                                    .FontSize(8).FontColor(Colors.White);
                            });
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

                    col.Item()
                        .Background(bg)
                        .Border(1).BorderColor(ColorBorde)
                        .Padding(12)
                        .Row(row =>
                        {
                            // ── Imagen ──────────────────────────────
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
                            });

                            // ── Info principal ───────────────────────
                            row.RelativeItem().PaddingLeft(12).Column(info =>
                            {
                                // Nombre + SKU en la misma fila
                                info.Item().Row(r =>
                                {
                                    r.RelativeItem()
                                        .Text(p.Name)
                                        .Bold().FontSize(13);

                                    r.AutoItem()
                                        .Background(ColorPrimario)
                                        .PaddingHorizontal(6).PaddingVertical(2)
                                        .Text($"SKU: {p.Sku}")
                                        .FontSize(8).FontColor(Colors.White);
                                });

                                info.Item().PaddingTop(4)
                                    .Text(p.Description ?? "Sin descripción")
                                    .FontSize(9).FontColor(ColorTextoSuave);

                                // Grid de atributos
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
                                });
                            });
                        });

                    col.Item().Height(6); // separación entre tarjetas
                }
            });

            // ── FOOTER ────────────────────────────────────────────────
            page.Footer().BorderTop(1).BorderColor(ColorBorde).PaddingTop(6).Row(row =>
            {
                row.RelativeItem()
                    .Text("Catálogo generado por NTwoStyle")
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