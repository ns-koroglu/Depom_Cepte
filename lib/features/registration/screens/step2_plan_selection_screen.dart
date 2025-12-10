

import 'package:depom_cepte/core/services/in_app_purchase_service.dart';
import 'package:depom_cepte/features/registration/providers/registration_provider.dart';
import 'package:depom_cepte/widgets/loading_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:provider/provider.dart';

class PlanSelectionScreen extends StatefulWidget {
  final VoidCallback onPurchaseSuccess;

  const PlanSelectionScreen({super.key, required this.onPurchaseSuccess});

  @override
  State<PlanSelectionScreen> createState() => _PlanSelectionScreenState();
}

class _PlanSelectionScreenState extends State<PlanSelectionScreen> {
  final InAppPurchaseService _iapService = InAppPurchaseService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    
    if (kIsWeb) {
      _bypassPurchaseForWeb();
    } else {
      _initializeIAP();
    }
  }

  
  void _bypassPurchaseForWeb() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          final provider =
              Provider.of<RegistrationProvider>(context, listen: false);
          
          provider.selectedPlanId = 'web_free_trial';
          widget.onPurchaseSuccess();
        }
      });
    });
  }

  Future<void> _initializeIAP() async {
    await _iapService.initStore();

    if (_iapService.products.isEmpty && mounted) {
      _iapService.products.addAll([
        ProductDetails(
          id: 'depomcepte_basic_monthly',
          title: 'Temel Paket',
          description: '3 Kullanıcı • 500 Ürün • 1,500 İşlem/Ay',
          price: '199.99 TL',
          rawPrice: 199.99,
          currencyCode: 'TRY',
        ),
        ProductDetails(
          id: 'depomcepte_pro_monthly',
          title: 'Profesyonel Paket',
          description: '10 Kullanıcı • 1,000 Ürün • 3,000 İşlem/Ay',
          price: '499.99 TL',
          rawPrice: 499.99,
          currencyCode: 'TRY',
        ),
      ]);
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _iapService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    
    if (kIsWeb) {
      return const LoadingWidget(message: 'Web paneli için yönlendiriliyor...');
    }

    return _isLoading
        ? const LoadingWidget(message: 'Abonelik paketleri yükleniyor...')
        : ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Text(
                'Abonelik Paketinizi Seçin',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ..._iapService.products.map((product) => _buildPlanCard(product)),
              _buildEnterpriseCard(),
            ],
          );
  }

  Widget _buildPlanCard(ProductDetails product) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(product.title,
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(product.price, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Text(product.description),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final provider =
                    Provider.of<RegistrationProvider>(context, listen: false);
                provider.selectedPlanId = product.id;
                widget.onPurchaseSuccess();
              },
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 40)),
              child: const Text('Bu Paketi Seç'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnterpriseCard() {
    return Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text('Kurumsal',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              const Text(
                  'Daha yüksek limitler ve çoklu depo desteği için bizimle iletişime geçin.'),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 40)),
                child: const Text('Bize Ulaşın'),
              )
            ],
          ),
        ));
  }
}
