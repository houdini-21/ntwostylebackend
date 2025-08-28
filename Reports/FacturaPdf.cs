using APIProcedimientos.Dtos.Request;
using QuestPDF.Fluent;
using QuestPDF.Infrastructure;
using QuestPDF.Helpers;

namespace APIProcedimientos.Reports
{
    public class FacturaPdf : IDocument
    {
        private readonly FacturaDto _factura;
        private readonly string _logoPath; // Ruta del logo

        public FacturaPdf(FacturaDto factura, string logoPath = null)
        {
            _factura = factura;
            _logoPath = logoPath;
        }

        public DocumentMetadata GetMetadata() => DocumentMetadata.Default;

        public void Compose(IDocumentContainer container)
        {
            container.Page(page =>
            {
                page.Margin(30); // Más margen
                page.Header().Row(row =>
                {
                    // Columna izquierda: Empresa y dirección
                    row.RelativeItem().Column(col =>
                    {
                        col.Item().Text(_factura.Empresa).Bold().FontSize(18);
                        col.Item().Text(_factura.Direccion).FontSize(10);
                        col.Item().Text($"Tel: {_factura.TelefonoEmpresa}").FontSize(10);
                    });

                    // Columna derecha: Logo y número de factura
                    row.ConstantItem(150).Column(col =>
                    {
                        if (!string.IsNullOrEmpty(_logoPath))
                        {
                            col.Item().Image(_logoPath).FitHeight(); // Ajusta tamaño del logo
                        }

                        col.Item().Text($"Factura N°: {_factura.venta_id}").Bold().FontSize(12);
                        col.Item().Text($"Fecha: {DateTime.Now:dd/MM/yyyy}").FontSize(10);
                    });
                });

                page.Content().Column(col =>
                {
                    col.Item().Text($"Cliente: {_factura.NombreCliente}").FontSize(12).Bold();
                    col.Item().PaddingTop(10).Table(table =>
                    {
                        // Columnas con más espacio
                        table.ColumnsDefinition(columns =>
                        {
                            columns.RelativeColumn(6); // Producto
                            columns.RelativeColumn(1); // Cant
                            columns.RelativeColumn(2); // Precio
                            columns.RelativeColumn(2); // Total
                        });

                        // Header
                        table.Header(header =>
                        {
                            header.Cell().Text("Producto").Bold();
                            header.Cell().Text("Cant.").Bold();
                            header.Cell().Text("Precio").Bold();
                            header.Cell().Text("Total").Bold();
                        });

                        // Filas
                        foreach (var item in _factura.Items)
                        {
                            table.Cell().PaddingVertical(5).Text(item.DescripcionProducto);
                            table.Cell().PaddingVertical(5).Text(item.Cantidad.ToString());
                            table.Cell().PaddingVertical(5).Text(item.Precio.ToString("C2"));
                            table.Cell().PaddingVertical(5).Text(item.TotalProducto.ToString("C2"));
                        }
                    });

                    col.Item().PaddingTop(10)
                        .AlignRight()
                        .Text($"Total: {_factura.TotalGlobal:C2}")
                        .FontSize(14)
                        .Bold();
                });
            });
        }
    }
}
