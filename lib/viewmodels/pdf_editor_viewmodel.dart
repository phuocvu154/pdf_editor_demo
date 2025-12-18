import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/overlay_item.dart';
import '../services/pdf_save_service.dart';

class PdfEditorViewModel extends ChangeNotifier {
  // PDF gốc
  Uint8List? pdfBytes;
  bool pdfLoaded = false;

  // Overlay items (text, image)
  List<OverlayItem> items = [];
  OverlayItem? selectedItem;

  // ============================================================
  // LOAD PDF
  // ============================================================

  Future<void> pickPdfFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result == null) return;

    final path = result.files.single.path;
    if (path == null) return;

    pdfBytes = await File(path).readAsBytes();
    pdfLoaded = true;

    notifyListeners();
  }

  // ============================================================
  // PDF VIEWER WIDGET
  // ============================================================

  Widget pdfViewer() {
    if (pdfBytes == null) {
      return const Center(child: Text("Không thể tải PDF"));
    }

    return PdfPreview(
      build: (format) => pdfBytes!,
      allowSharing: false,
      allowPrinting: false,
      canChangeOrientation: false,
      canChangePageFormat: false,
    );
  }

  // ============================================================
  // ADD TEXT
  // ============================================================

  void addText() {
    items.add(
      OverlayItem(
        type: OverlayType.text,
        position: const Offset(50, 50),
        data: "Nhập nội dung",
      ),
    );
    notifyListeners();
  }

  // ============================================================
  // ADD IMAGE
  // ============================================================

  Future<void> addImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);

    if (result == null) return;

    final bytes = result.files.single.bytes;
    if (bytes == null) return;

    items.add(
      OverlayItem(
        type: OverlayType.image,
        position: const Offset(80, 80),
        data: bytes,
      ),
    );

    notifyListeners();
  }

  // ============================================================
  // SELECT / MOVE / SCALE
  // ============================================================

  void selectItem(OverlayItem item) {
    selectedItem = item;
    notifyListeners();
  }

  void moveSelectedItem(Offset delta) {
    if (selectedItem == null) return;
    selectedItem!.position += delta;
    notifyListeners();
  }

  void scaleSelectedItem(double scale) {
    if (selectedItem == null) return;
    selectedItem!.scale = scale;
    notifyListeners();
  }

  // ============================================================
  // RENDER OVERLAY -> PNG
  // (Vẽ toàn bộ overlay items thành 1 PNG để dán lên PDF)
  // ============================================================

  Future<Uint8List> renderOverlayToPng(Size size) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Vẽ background trong suốt
    canvas.drawColor(const Color(0x00000000), BlendMode.src);

    for (final item in items) {
      if (item.type == OverlayType.text) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: item.data,
            style: const TextStyle(
              fontSize: 22,
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        canvas.save();
        canvas.translate(item.position.dx, item.position.dy);
        canvas.scale(item.scale);
        textPainter.paint(canvas, Offset.zero);
        canvas.restore();
      }

      if (item.type == OverlayType.image) {
        final codec = await ui.instantiateImageCodec(item.data);
        final frame = await codec.getNextFrame();
        final img = frame.image;

        final rect = Rect.fromLTWH(
          item.position.dx,
          item.position.dy,
          img.width * item.scale,
          img.height * item.scale,
        );

        canvas.drawImageRect(
          img,
          Offset.zero & Size(img.width.toDouble(), img.height.toDouble()),
          rect,
          Paint(),
        );
      }
    }

    final picture = recorder.endRecording();
    final uiImage = await picture.toImage(
      size.width.toInt(),
      size.height.toInt(),
    );

    final byteData = await uiImage.toByteData(format: ui.ImageByteFormat.png);

    return byteData!.buffer.asUint8List();
  }

  // ============================================================
  // EXPORT PDF
  // ============================================================

  Future<void> exportPdf() async {
    if (pdfBytes == null) return;

    // Render overlay thành PNG (kích thước theo A4 hoặc theo trang PDF)
    final overlay = await renderOverlayToPng(
      const Size(1240, 1754), // tương đương A4 150 dpi
    );

    final editedPdf = await PdfSaveService().mergeOverlayOnPdf(
      pdfBytes!,
      overlay,
    );

    await Printing.sharePdf(bytes: editedPdf, filename: "edited.pdf");
  }
}
