

import 'package:depom_cepte/core/services/report_service.dart';
import 'package:depom_cepte/core/services/barcode_service.dart';
import 'package:flutter/foundation.dart';


import 'web_pdf_service.dart' if (dart.library.io) 'web_pdf_service_stub.dart';

class PlatformPdfService {
  static Future<void> generateAndShareStockPdf({String? branchId}) async {
    if (kIsWeb) {
      
      final webPdfService = WebPdfService();
      await webPdfService.generateAndDownloadStockPdf(branchId: branchId);
    } else {
      
      final reportService = ReportService();
      await reportService.generateAndShareStockPdf(branchId: branchId);
    }
  }

  static Future<void> printBarcode({
    required String productName,
    required String barcodeData,
    String? branchId,
  }) async {
    if (kIsWeb) {
      
      final webPdfService = WebPdfService();
      await webPdfService.generateAndDownloadBarcodePdf(
        productName: productName,
        barcodeData: barcodeData,
        branchId: branchId,
      );
    } else {
      
      final barcodeService = BarcodeService();
      await barcodeService.printBarcode(
        productName: productName,
        barcodeData: barcodeData,
        branchId: branchId,
      );
    }
  }
}
