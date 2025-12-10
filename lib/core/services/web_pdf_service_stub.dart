


class WebPdfService {
  Future<void> generateAndDownloadStockPdf({String? branchId}) async {
    throw UnsupportedError('WebPdfService is only supported on web platform');
  }

  Future<void> generateAndDownloadBarcodePdf({
    required String productName,
    required String barcodeData,
    String? branchId,
  }) async {
    throw UnsupportedError('WebPdfService is only supported on web platform');
  }
}
