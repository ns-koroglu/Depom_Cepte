

import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart';


import 'dart:html' as html
    show
        Blob,
        Url,
        AnchorElement,
        document; 

class WebPdfService {
  final DatabaseService _dbService = DatabaseService();

  
  static Future<pw.Font> _loadTurkishFont() async {
    try {
      final fontData =
          await rootBundle.load('assets/fonts/NotoSans-Regular.ttf');
      return pw.Font.ttf(fontData);
    } catch (e) {
      debugPrint('Font yükleme hatası: $e');
      
      return pw.Font.helvetica();
    }
  }

  static Future<pw.Font> _loadTurkishBoldFont() async {
    try {
      final fontData = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
      return pw.Font.ttf(fontData);
    } catch (e) {
      debugPrint('Bold font yükleme hatası: $e');
      
      return pw.Font.helveticaBold();
    }
  }

  Future<void> generateAndDownloadStockPdf({String? branchId}) async {
    try {
      
      final List<ProductModel> products =
          await _dbService.getProducts(branchId: branchId);

      
      final turkishFont = await _loadTurkishFont();
      final turkishBoldFont = await _loadTurkishBoldFont();

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(
            base: turkishFont,
            bold: turkishBoldFont,
          ),
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Stok Durum Raporu${branchId != null ? ' - Şube $branchId' : ''} - ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: [
                  'Ürün Adı',
                  'Barkod',
                  'Toplam Stok',
                  'Depo Stok',
                  'Tezgah Stok',
                  'Min Stok'
                ],
                data: products
                    .map((product) => [
                          product.name,
                          product.barcode ?? '-',
                          product.totalStock.toString(),
                          product.warehouseStock.toString(),
                          product.counterStock.toString(),
                          product.minStock.toString(),
                        ])
                    .toList(),
                border: pw.TableBorder.all(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.grey300),
                cellHeight: 30,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.center,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                  4: pw.Alignment.centerRight,
                  5: pw.Alignment.centerRight,
                },
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Toplam Ürün Sayısı: ${products.length}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ];
          },
        ),
      );

      
      final pdfBytes = await pdf.save();

      
      final blob = html.Blob([pdfBytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.document.createElement('a') as html.AnchorElement
        ..href = url
        ..style.display = 'none'
        ..download = 'stok_raporu_${DateTime.now().millisecondsSinceEpoch}.pdf';

      html.document.body?.children.add(anchor);
      anchor.click();
      html.document.body?.children.remove(anchor);
      html.Url.revokeObjectUrl(url);
    } catch (e) {
      debugPrint('PDF oluşturma hatası: $e');
      rethrow;
    }
  }

  Future<void> generateAndDownloadBarcodePdf({
    required String productName,
    required String barcodeData,
    String? branchId,
  }) async {
    try {
      
      final turkishFont = await _loadTurkishFont();
      final turkishBoldFont = await _loadTurkishBoldFont();

      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(
            base: turkishFont,
            bold: turkishBoldFont,
          ),
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  pw.Text(
                    productName,
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 24,
                    ),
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

      
      final pdfBytes = await pdf.save();

      
      final blob = html.Blob([pdfBytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.document.createElement('a') as html.AnchorElement
        ..href = url
        ..style.display = 'none'
        ..download =
            'barkod_${productName.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf';

      html.document.body?.children.add(anchor);
      anchor.click();
      html.document.body?.children.remove(anchor);
      html.Url.revokeObjectUrl(url);
    } catch (e) {
      debugPrint('Barkod PDF oluşturma hatası: $e');
      rethrow;
    }
  }
}
