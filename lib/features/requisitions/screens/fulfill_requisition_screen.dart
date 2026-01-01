

import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/models/requisition_model.dart';
import 'package:depom_cepte/core/models/transaction_model.dart';
import 'package:depom_cepte/core/repositories/stock_repository.dart';
import 'package:depom_cepte/core/services/auth_service.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/core/services/notification_service.dart';
import 'package:depom_cepte/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

class FulfillRequisitionScreen extends StatefulWidget {
  final List<RequisitionModel> requisitions;
  const FulfillRequisitionScreen({super.key, required this.requisitions});

  @override
  State<FulfillRequisitionScreen> createState() =>
      _FulfillRequisitionScreenState();
}

class _FulfillRequisitionScreenState extends State<FulfillRequisitionScreen> {
  final DatabaseService _dbService = DatabaseService();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  int _currentIndex = 0;
  late List<bool> _barcodeMatches;
  List<ProductModel?> _products = [];

  @override
  void initState() {
    super.initState();
    _barcodeMatches = List<bool>.filled(widget.requisitions.length, false);
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    final fetchedProducts = await Future.wait(
      widget.requisitions.map((req) => _dbService.getProduct(req.productId)),
    );
    if (mounted) {
      setState(() {
        _products = fetchedProducts;
        _isLoading = false;
      });
    }
  }

  Future<void> _scanBarcodeForCurrentProduct() async {
    
    final product = _products[_currentIndex];
    if (product == null) return;

    if (product.barcode == null || product.barcode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Bu ürünün barkodu yok. Doğrulama atlandı.'),
        backgroundColor: Colors.orange,
      ));
      setState(() {
        _barcodeMatches[_currentIndex] = true;
        _moveToNextProduct();
      });
      return;
    }

    final scannedBarcode = await Navigator.push<String?>(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text('${product.name} için Barkod Okut')),
          body: MobileScanner(
            onDetect: (capture) {
              final code = capture.barcodes.first.rawValue;
              if (code != null) {
                Navigator.pop(context, code);
              }
            },
          ),
        ),
      ),
    );

    if (scannedBarcode != null && mounted) {
      if (scannedBarcode == product.barcode) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Doğru ürün.'),
          backgroundColor: Colors.green,
        ));
        setState(() {
          _barcodeMatches[_currentIndex] = true;
          _moveToNextProduct();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Yanlış ürün! Lütfen doğru ürünü okutun.'),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  void _moveToNextProduct() {
    if (_currentIndex < widget.requisitions.length - 1) {
      setState(() => _currentIndex++);
    }
  }

  bool get _areAllProductsVerified => _barcodeMatches.every((match) => match);

  Future<void> _completeBatchTransfer() async {
    if (!_areAllProductsVerified) return;
    setState(() => _isLoading = true);

    try {
      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        throw Exception("Giriş yapan kullanıcı bulunamadı.");
      }

      final stockRepository = context.read<StockRepository>();
      final notes =
          'Tezgah isteği (${widget.requisitions.first.batchId}) için transfer';

      for (int i = 0; i < widget.requisitions.length; i++) {
        final requisition = widget.requisitions[i];
        final product = _products[i];
        if (product == null) continue;

        
        await stockRepository.performStockTransaction(
          product: product,
          quantityChange: -requisition.requestedQuantity,
          type: TransactionType.transfer,
          warehouseId: 'warehouse',
          notes: notes,
          context: context,
        );

        
        await stockRepository.performStockTransaction(
          product: product,
          quantityChange: requisition.requestedQuantity,
          type: TransactionType.transfer,
          warehouseId: 'counter',
          notes: notes,
          context: context,
        );

        await _dbService.updateRequisition(requisition.id, {
          'status': RequisitionStatus.fulfilled.name,
          'fulfilled_by_uid': currentUser.uid,
          'fulfilled_at': DateTime.now().toIso8601String(),
        });
      }

      final firstReq = widget.requisitions.first;
      await NotificationService().sendNotificationToRole(
        title: 'Malzeme İsteği Karşılandı',
        body: '${widget.requisitions.length} kalem ürün isteğiniz hazır.',
        targetRole: 'tezgah',
        type: 'delivery_ready',
        data: {
          'batchId': firstReq.batchId,
          'productCount': widget.requisitions.length
        },
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Malzemeler başarıyla transfer edildi.'),
          backgroundColor: Colors.green,
        ));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Hata: $e'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Malzeme İsteğini Karşıla')),
        body: const LoadingWidget(message: 'İşlemler hazırlanıyor...'),
      );
    }

    if (_products.isEmpty || _products.length != widget.requisitions.length) {
      return Scaffold(
        appBar: AppBar(title: const Text('Malzeme İsteğini Karşıla')),
        body: const Center(child: Text('Ürün bilgileri yüklenemedi.')),
      );
    }

    final currentRequisition = widget.requisitions[_currentIndex];
    final currentProduct = _products[_currentIndex]!;
    final isCurrentProductVerified = _barcodeMatches[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
            'İsteği Karşıla (${_currentIndex + 1}/${widget.requisitions.length})'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ürün Adı: ${currentRequisition.productName}',
                        style: Theme.of(context).textTheme.titleLarge),
                    Text(
                        'İstenen Miktar: ${currentRequisition.requestedQuantity}',
                        style: Theme.of(context).textTheme.titleMedium),
                    const Divider(),
                    Text(
                        'Raf Bilgisi: ${currentProduct.shelfInfo ?? 'Belirtilmemiş'}',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    Text('Depodaki Stok: ${currentProduct.warehouseStock}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: isCurrentProductVerified
                  ? null
                  : _scanBarcodeForCurrentProduct,
              icon: Icon(isCurrentProductVerified
                  ? Icons.check
                  : Icons.qr_code_scanner),
              label: Text(isCurrentProductVerified
                  ? 'ÜRÜN DOĞRULANDI'
                  : 'Ürünü Doğrula'),
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor:
                      isCurrentProductVerified ? Colors.grey : null),
            ),
            const Spacer(),
            if (_areAllProductsVerified)
              ElevatedButton.icon(
                onPressed: _completeBatchTransfer,
                icon: const Icon(Icons.check_circle),
                label: const Text('Tüm Transferi Onayla'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
