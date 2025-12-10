


import 'dart:io';
import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class ReportService {
  final DatabaseService _dbService = DatabaseService();

  Future<void> generateAndShareStockPdf({String? branchId}) async {
    final List<ProductModel> products =
        await _dbService.getProducts(branchId: branchId);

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
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Stok Durum Raporu${branchId != null ? ' - Şube $branchId' : ''} - ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 20),
              ),
            ),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headers: [
                'Ürün Adı',
                'Barkod',
                'Depo Stoku',
                'Tezgah Stoku',
                'Toplam Stok',
                'Min Stok'
              ],
              data: products
                  .map((product) => [
                        product.name,
                        product.barcode ?? '-',
                        product.warehouseStock.toString(),
                        product.counterStock.toString(),
                        product.totalStock.toString(),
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
          ];
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File(
        "${output.path}/stok_raporu_${DateTime.now().millisecondsSinceEpoch}.pdf");
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles(
      [XFile(file.path)],
      text:
          'Depom Cepte - Stok Raporu${branchId != null ? ' (Şube $branchId)' : ''}',
    );
  }
}
