import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Captures the rendered student result card and places it on one A4 page.
abstract final class ResultCardImagePdfService {
  /// Opens the platform print dialog with a single-page A4 portrait PDF.
  ///
  /// The widget must already be mounted and painted inside [boundaryKey].
  static Future<void> print({
    required GlobalKey boundaryKey,
    required String fileName,
  }) async {
    final renderObject = boundaryKey.currentContext?.findRenderObject();

    if (renderObject is! RenderRepaintBoundary) {
      throw StateError('The student result card is not ready for PDF export.');
    }

    final ui.Image capturedImage = await renderObject.toImage(pixelRatio: 3);

    try {
      final byteData = await capturedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        throw StateError('Could not encode the result card image.');
      }

      final imageBytes = byteData.buffer.asUint8List();
      final pdfImage = pw.MemoryImage(imageBytes);
      final document = pw.Document();

      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(18),
          build: (_) => pw.Center(
            child: pw.Image(
              pdfImage,
              fit: pw.BoxFit.contain,
            ),
          ),
        ),
      );

      final pdfBytes = await document.save();

      await Printing.layoutPdf(
        name: fileName,
        onLayout: (_) async => pdfBytes,
      );
    } finally {
      capturedImage.dispose();
    }
  }
}
