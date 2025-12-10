


import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class BarcodeService {
  Future<void> printBarcode({
    required String productName,
    required String barcodeData,
    String? branchId,
  }) async {
    final fontData = await rootBundle.load("assets/fonts/NotoSans-Regular.ttf");
    final boldFontData =
        await rootBundle.load("assets/fonts/NotoSans-Bold.ttf");
    final ttf = pw.Font.ttf(fontData);
    final boldTtf = pw.Font.ttf(boldFontData);

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: ttf,
        bold: boldTtf,
      ),
    );

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                pw.Text(
                  productName,
                  style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold, fontSize: 24),
                ),
                pw.SizedBox(height: 20),
                pw.BarcodeWidget(
                  barcode: pw.Barcode.code128(),
                  data: barcodeData,
                  width: 400,
                  height: 150,
                  drawText: false,
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  barcodeData,
                  style: const pw.TextStyle(fontSize: 18),
                ),
                if (branchId != null) ...[
                  pw.SizedBox(height: 10),
                  pw.Text(
                    'Şube: $branchId',
                    style: pw.TextStyle(
                      fontSize: 12,
                      color: PdfColors.grey600,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File(
        "${output.path}/barkod_${DateTime.now().millisecondsSinceEpoch}.pdf");
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles(
      [XFile(file.path)],
      text:
          '$productName için Barkod${branchId != null ? ' (Şube $branchId)' : ''}',
    );
  }
}
