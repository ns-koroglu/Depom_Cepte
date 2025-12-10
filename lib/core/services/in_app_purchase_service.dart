

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

const String _basicMonthlyId = 'depomcepte_basic_monthly';
const String _proMonthlyId = 'depomcepte_pro_monthly';
const List<String> _productIds = <String>[_basicMonthlyId, _proMonthlyId];

class InAppPurchaseService {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  List<ProductDetails> products = <ProductDetails>[];

  
  final StreamController<PurchaseDetails> _purchaseUpdatedController =
      StreamController<PurchaseDetails>.broadcast();
  Stream<PurchaseDetails> get purchaseUpdated =>
      _purchaseUpdatedController.stream;

  Future<void> initStore() async {
    
    if (kIsWeb) {
      debugPrint("In-App Purchase web'de desteklenmiyor, atlanıyor.");
      products = <ProductDetails>[];
      return;
    }

    final bool isAvailable = await _inAppPurchase.isAvailable();
    if (!isAvailable) {
      debugPrint("Satın alma mağazası kullanılamıyor.");
      products = <ProductDetails>[];
      return;
    }

    final ProductDetailsResponse productDetailResponse =
        await _inAppPurchase.queryProductDetails(_productIds.toSet());

    if (productDetailResponse.error != null) {
      debugPrint("Ürün detayları hatası: ${productDetailResponse.error}");
      products = <ProductDetails>[];
      return;
    }

    if (productDetailResponse.productDetails.isEmpty) {
      debugPrint("Hiç ürün detayı bulunamadı.");
      products = <ProductDetails>[];
      return;
    }

    products = productDetailResponse.productDetails;

    _subscription = _inAppPurchase.purchaseStream.listen(
      (List<PurchaseDetails> purchaseDetailsList) {
        _listenToPurchaseUpdated(purchaseDetailsList);
      },
      onDone: () {
        _subscription?.cancel();
      },
      onError: (Object error) {
        
      },
    );
  }

  void _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.purchased ||
          purchaseDetails.status == PurchaseStatus.restored) {
        _purchaseUpdatedController.add(purchaseDetails);
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        _purchaseUpdatedController.add(purchaseDetails);
        debugPrint("Satın alma hatası: ${purchaseDetails.error}");
      }

      if (purchaseDetails.pendingCompletePurchase) {
        _inAppPurchase.completePurchase(purchaseDetails);
      }
    }
  }

  Future<void> buySubscription(ProductDetails productDetails) async {
    final PurchaseParam purchaseParam =
        PurchaseParam(productDetails: productDetails);
    await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }

  void dispose() {
    
    _subscription?.cancel();
    _purchaseUpdatedController.close();
  }
}
