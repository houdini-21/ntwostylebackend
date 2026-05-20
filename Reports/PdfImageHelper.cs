using SkiaSharp;

namespace APIProcedimientos.Reports;

internal static class PdfImageHelper
{
    private const int MaxSide = 300;

    public static byte[]? LoadResized(string fullPath)
    {
        if (!File.Exists(fullPath)) return null;
        try
        {
            using var bitmap = SKBitmap.Decode(fullPath);
            if (bitmap == null) return null;

            float scale = Math.Min((float)MaxSide / bitmap.Width, (float)MaxSide / bitmap.Height);

            if (scale < 1f)
            {
                int w = (int)(bitmap.Width * scale);
                int h = (int)(bitmap.Height * scale);
                using var resized = bitmap.Resize(new SKImageInfo(w, h), SKFilterQuality.Medium);
                if (resized == null) return null;
                using var img = SKImage.FromBitmap(resized);
                using var data = img.Encode(SKEncodedImageFormat.Jpeg, 82);
                return data?.ToArray();
            }
            else
            {
                using var img = SKImage.FromBitmap(bitmap);
                using var data = img.Encode(SKEncodedImageFormat.Jpeg, 82);
                return data?.ToArray();
            }
        }
        catch { return null; }
    }
}
