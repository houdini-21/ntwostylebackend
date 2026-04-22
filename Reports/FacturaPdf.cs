using APIProcedimientos.Dtos.Request;
using QuestPDF.Fluent;
using QuestPDF.Infrastructure;
using QuestPDF.Helpers;
using System.Globalization;

namespace APIProcedimientos.Reports
{
    public class FacturaPdf : IDocument
    {
        private readonly FacturaDto _factura;
        private static readonly CultureInfo _cultura = new CultureInfo("en-US");

        public FacturaPdf(FacturaDto factura)
        {
            _factura = factura;
        }

        public DocumentMetadata GetMetadata() => DocumentMetadata.Default;

        private string Moneda(decimal valor) => valor.ToString("C2", _cultura);

        public void Compose(IDocumentContainer container)
        {
            container.Page(page =>
            {
                page.Size(PageSizes.A4);
                page.Margin(40);
                page.DefaultTextStyle(x => x.FontFamily("Arial").FontSize(10));

                // ── HEADER ──────────────────────────────────────────────
                page.Header().Column(col =>
                {
                    col.Item().Row(row =>
                    {
                        // Izquierda: número de factura
                        row.RelativeItem().Column(left =>
                        {
                            left.Item()
                                .Text($"Factura N°: {_factura.venta_id}")
                                .Bold().FontSize(20);

                            left.Item()
                                .Text($"Fecha: {DateTime.Now:dd/MM/yyyy}")
                                .FontSize(10)
                                .FontColor("#6B7280");
                        });

                        // Derecha: cliente
                        row.RelativeItem().AlignRight().Column(right =>
                        {
                            right.Item()
                                .Text("Cliente")
                                .FontSize(9)
                                .FontColor("#6B7280");

                            right.Item()
                                .Text(_factura.NombreCliente)
                                .Bold().FontSize(13);
                        });
                    });

                    // Línea divisoria
                    col.Item().PaddingTop(10)
                        .BorderBottom(2)
                        .BorderColor("#1F2937");

                    col.Item().Height(10);
                });

                // ── CONTENT ──────────────────────────────────────────────
                page.Content().Column(col =>
                {
                    col.Item().Table(table =>
                    {
                        table.ColumnsDefinition(columns =>
                        {
                            columns.RelativeColumn(6);  // Producto
                            columns.RelativeColumn(1);  // Cant
                            columns.RelativeColumn(2);  // Precio
                            columns.RelativeColumn(2);  // Total
                        });

                        // Encabezado de tabla
                        table.Header(header =>
                        {
                            void HeaderCell(string texto, bool alinearDerecha = false)
                            {
                                var cell = header.Cell()
                                    .Background("#1F2937")
                                    .PaddingVertical(8)
                                    .PaddingHorizontal(6);

                                if (alinearDerecha)
                                {
                                    cell.AlignRight()
                                        .Text(texto)
                                        .Bold()
                                        .FontSize(10)
                                        .FontColor(Colors.White);
                                }
                                else
                                {
                                    cell.Text(texto)
                                        .Bold()
                                        .FontSize(10)
                                        .FontColor(Colors.White);
                                }
                            }

                            HeaderCell("Producto");
                            HeaderCell("Cant.", true);
                            HeaderCell("Precio Unitario", true);
                            HeaderCell("Total", true);
                        });
                        // Filas
                        bool filaPar = false;
                        foreach (var item in _factura.Items)
                        {
                            var bg = filaPar ? Color.FromHex("#F9FAFB") : Colors.White;
                            filaPar = !filaPar;

                            table.Cell().Background(bg).PaddingVertical(8).PaddingHorizontal(6)
                                .Text(item.Sku);

                            table.Cell().Background(bg).PaddingVertical(8).PaddingHorizontal(6)
                                .AlignRight().Text(item.Cantidad.ToString());

                            table.Cell().Background(bg).PaddingVertical(8).PaddingHorizontal(6)
                                .AlignRight().Text(Moneda(item.Precio));

                            table.Cell().Background(bg).PaddingVertical(8).PaddingHorizontal(6)
                                .AlignRight().Text(Moneda(item.TotalProducto));
                        }
                    });

                    // Línea y total
                    col.Item().PaddingTop(5)
                        .BorderBottom(1)
                        .BorderColor("#E5E7EB");

                    col.Item().PaddingTop(10).AlignRight().Row(row =>
                    {
                        row.AutoItem()
                            .Background("#1F2937")
                            .Padding(12)
                            .Text($"Total:  {Moneda(_factura.TotalGlobal)}")
                            .Bold()
                            .FontSize(14)
                            .FontColor(Colors.White);
                    });
                });

                // ── FOOTER ───────────────────────────────────────────────
                page.Footer()
                    .AlignCenter()
                    .Text($"Gracias por su compra")
                    .FontSize(9)
                    .FontColor("#9CA3AF");
            });
        }
    }
}