import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfSaveService {
  Future<Uint8List> mergeOverlayOnPdf(
    Uint8List originalPdf,
    Uint8List overlayPng,
  ) async {
    final doc = pw.Document();

    // Rasterize PDF → list của PdfRasterPage
    final pages = await Printing.raster(originalPdf, dpi: 144);

    // duyệt từng trang PDF
    await for (final page in pages) {
      // Lấy PNG của trang PDF trực tiếp
      final bgBytes = await page.toPng(); // <-- KHÔNG lỗi

      // Convert PNG thành pw.MemoryImage
      final pwBg = pw.MemoryImage(bgBytes);
      final pwOv = pw.MemoryImage(overlayPng);

      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(
            page.width.toDouble(),
            page.height.toDouble(),
          ),
          build: (pw.Context ctx) {
            return pw.Stack(
              children: [
                pw.Positioned.fill(child: pw.Image(pwBg, fit: pw.BoxFit.cover)),
                pw.Positioned.fill(
                  child: pw.Image(pwOv, fit: pw.BoxFit.contain),
                ),
              ],
            );
          },
        ),
      );
    }

    return doc.save();
  }
}
