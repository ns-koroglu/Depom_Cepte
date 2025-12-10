

import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/widgets/empty_state_widget.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class CounterStockCountScreen extends StatefulWidget {
  const CounterStockCountScreen({super.key});

  @override
  State<CounterStockCountScreen> createState() =>
      _CounterStockCountScreenState();
}

class _CounterStockCountScreenState extends State<CounterStockCountScreen> {
  
  final Map<ProductModel, TextEditingController> _countedProducts = {};
  bool _isLoading = false;

  Future<void> _showProductSelectionDialog() async {
    final selectedProduct = await showDialog<ProductModel>(
      context: context,
      builder: (context) => const _ProductSelectionDialog(),
    );

    if (selectedProduct != null &&
        !_countedProducts.containsKey(selectedProduct)) {
      setState(() {
        _countedProducts[selectedProduct] = TextEditingController();
      });
    }
  }

  
  Future<void> _saveStockCount() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final dbService = DatabaseService();

      for (var entry in _countedProducts.entries) {
        final product = entry.key;
        final count = double.tryParse(entry.value.text) ?? 0.0;
        
        await dbService.updateProduct(product.id, {
          'counter_stock': count,
          'last_updated': DateTime.now().toIso8601String(),
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Tezgah stokları başarıyla güncellendi.'),
              backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final countedItems = _countedProducts.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tezgah Stok Sayımı'),
      ),
      body: _countedProducts.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.playlist_add_check,
              message:
                  'Sayım listesine ürün eklemek için aşağıdaki butonu kullanın.',
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: countedItems.length,
              itemBuilder: (context, index) {
                final product = countedItems[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(product.name),
                    subtitle: Text('Birim: ${product.unit}'),
                    trailing: SizedBox(
                      width: 80,
                      child: TextFormField(
                        controller: _countedProducts[product],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(hintText: 'Miktar'),
                      ),
                    ),
                  ),
                );
              },
            ),
      bottomSheet: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Ürün Ekle'),
                onPressed: _showProductSelectionDialog,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: _isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text('Sayımı Kaydet'),
                onPressed: _isLoading || _countedProducts.isEmpty
                    ? null
                    : _saveStockCount,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _ProductSelectionDialog extends StatefulWidget {
  const _ProductSelectionDialog();

  @override
  State<_ProductSelectionDialog> createState() =>
      _ProductSelectionDialogState();
}

class _ProductSelectionDialogState extends State<_ProductSelectionDialog> {
  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sayım için Ürün Seç'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(labelText: 'Ürün ara...'),
              onChanged: (value) => setState(() {}),
            ),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable:
                    Hive.box<ProductModel>('products').listenable(),
                builder: (context, Box<ProductModel> box, _) {
                  final filteredList = box.values
                      .where((p) => p.name
                          .toLowerCase()
                          .contains(_searchController.text.toLowerCase()))
                      .toList();
                  return ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final product = filteredList[index];
                      return ListTile(
                        title: Text(product.name),
                        onTap: () => Navigator.of(context).pop(product),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
