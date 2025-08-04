using APIProcedimientos.Dtos.Request;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;

public class ReporteInventarioPdf : IDocument
{
    private readonly List<ProductoReport> _productos;
    private readonly string _baseRutaImagen;

    public ReporteInventarioPdf(List<ProductoReport> productos, string baseRutaImagen)
    {
        _productos = productos;
        _baseRutaImagen = baseRutaImagen;
    }

    public DocumentMetadata GetMetadata() => DocumentMetadata.Default;

    public void Compose(IDocumentContainer container)
    {
        container.Page(page =>
        {
            page.Margin(20);
            page.Content().Column(col =>
            {
                col.Item().Text("Reporte de Inventario").FontSize(22).Bold().AlignCenter();

                foreach (var producto in _productos)
                {
                    col.Item().PaddingVertical(10).Row(row =>
                    {
                        row.RelativeItem(3).Column(info =>
                        {
                            info.Item().Text($"Nombre: {producto.Name}").Bold();
                            info.Item().Text($"SKU: {producto.Sku}");
                            info.Item().Text($"Descripción: {producto.Description}");
                            info.Item().Text($"Marca: {producto.Brand}");
                            info.Item().Text($"Tipo: {producto.ProductType}");
                            info.Item().Text($"Material: {producto.ProductMaterial}");
                            info.Item().Text($"Color: {producto.Color}");
                            info.Item().Text($"Talla: {producto.Size}");
                            info.Item().Text($"Stock: {producto.Stock}");
                            info.Item().Text($"Estado: {(producto.Status ? "Activo" : "Inactivo")}");
                        });

                        var rutaCompleta = Path.Combine(_baseRutaImagen, Path.GetFileName(producto.Path ?? ""));

                        if (File.Exists(rutaCompleta))
                        {
                            row.ConstantItem(100).Element(container =>
                            {
                                container
                                    .Height(80)
                                    .Image(Image.FromFile(rutaCompleta))
                                    .FitArea();
                            });
                        }
                        else
                        {
                            row.ConstantItem(100).Text("[Imagen no encontrada]").FontSize(8).Italic();
                        }
                    });

                    col.Item()
                        .LineHorizontal(1)
                        .LineColor(Colors.Grey.Lighten2);
                }
            });
        });
    }
}
