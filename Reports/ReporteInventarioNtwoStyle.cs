using APIProcedimientos.Dtos.Request;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;
using System;
using System.Collections.Generic;

public class InventoryReport : IDocument
{
    private readonly InventoryResponse _data;

    public InventoryReport(InventoryResponse data)
    {
        _data = data;
    }

    public DocumentMetadata GetMetadata() => DocumentMetadata.Default;

    public void Compose(IDocumentContainer container)
    {
        container.Page(page =>
        {
            page.Margin(30);
            page.Size(PageSizes.A4);

            // Encabezado
            page.Header().Column(col =>
            {
                col.Item().AlignCenter().Text("NTWOSTYLE").SemiBold().FontSize(20);
                col.Item().AlignCenter().Text("Reporte de Inventario (Ingresos / Ventas)").FontSize(14);
                col.Item().AlignCenter().Text($"Fecha de generación: {DateTime.Now:dd/MM/yyyy HH:mm}");
            });

            page.Content().Column(content =>
            {
                // Resumen general
                content.Item().PaddingVertical(10).Column(summary =>
                {
                    summary.Item().Text($"Movimientos totales: {_data.Result.Count}").Bold();
                    summary.Item().Text($"Total General: ${_data.Result.FirstOrDefault()?.TotalVentaGeneral:N2}").Bold().FontSize(13);
                });

                content.Item().LineHorizontal(1);

                // Detalle de movimientos
                foreach (var mov in _data.Result)
                {
                    content.Item().PaddingVertical(10).Column(movCol =>
                    {
                        movCol.Item().Text($"Movimiento #{mov.Id} - {mov.MovementType}").Bold().FontSize(12);
                        movCol.Item().Text($"Fecha: {mov.MovementDate:dd/MM/yyyy HH:mm}");
                        movCol.Item().Text($"Observación: {mov.Observation}");
                        movCol.Item().Text($"Total Venta: {(mov.TotalVenta.HasValue ? $"${mov.TotalVenta:N2}" : "N/A")}")
                                      .Bold();

                        if (mov.Products != null && mov.Products.Count > 0)
                        {
                            movCol.Item().Table(table =>
                            {
                                table.ColumnsDefinition(columns =>
                                {
                                    columns.RelativeColumn(2); // Producto
                                    columns.RelativeColumn(3); // Descripción
                                    columns.RelativeColumn(2); // Estado
                                    columns.RelativeColumn(1); // Cantidad
                                    columns.RelativeColumn(2); // Precio Total
                                });

                                // Encabezado
                                table.Header(header =>
                                {
                                    header.Cell().Text("Producto").Bold();
                                    header.Cell().Text("Descripción").Bold();
                                    header.Cell().Text("Estado").Bold();
                                    header.Cell().Text("Cantidad").Bold();
                                    header.Cell().Text("Precio Total").Bold();
                                });

                                // Filas
                                foreach (var prod in mov.Products)
                                {
                                    table.Cell().Text(prod.ProductName);
                                    table.Cell().Text(prod.ProductDescription);
                                    table.Cell().Text(prod.ProductStatus);
                                    table.Cell().Text(prod.TotalQuantity.ToString());
                                    table.Cell().Text($"${prod.TotalPrice:N2}");
                                }
                            });
                        }
                        else
                        {
                            movCol.Item().Text("No hay productos asociados").Italic().FontSize(10);
                        }
                    });

                    content.Item().LineHorizontal(0.5f); // Separador entre movimientos
                }
            });

            // Pie de página
            page.Footer()
                .AlignCenter()
                .Text(x =>
                {
                    x.Span("Página ");
                    x.CurrentPageNumber();
                    x.Span(" de ");
                    x.TotalPages();
                });
        });
    }
}
