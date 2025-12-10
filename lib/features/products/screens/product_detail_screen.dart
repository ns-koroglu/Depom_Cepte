

import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/models/transaction_model.dart';
import 'package:depom_cepte/core/models/user_model.dart';
import 'package:depom_cepte/core/models/warehouse_model.dart';
import 'package:depom_cepte/core/providers/user_provider.dart';
import 'package:depom_cepte/core/repositories/stock_repository.dart';
import 'package:depom_cepte/core/services/platform_pdf_service.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/features/products/screens/add_edit_product_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final DatabaseService _dbService = DatabaseService();

  Future<void> _showDeleteConfirmationDialog() async {
    
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Ürünü Sil'),
          content: const SingleChildScrollView(
            child: Text(
                'Bu ürünü kalıcı olarak silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.'),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('İptal'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('SİL'),
              onPressed: () async {
                try {
                  await _dbService.deleteProduct(widget.product.id);
                  if (mounted) {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('${widget.product.name} başarıyla silindi.'),
                          backgroundColor: Colors.green),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('Hata: $e'),
                          backgroundColor: Colors.red),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showSuccessAnimation() {
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.of(context).pop();
          }
        });
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset('assets/success_animation.json',
                    width: 100, height: 100, repeat: false),
                const SizedBox(height: 16),
                const Text('İşlem Başarılı!',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showStockOperationDialog({required bool isEntry}) {
    final quantityController = TextEditingController();
    final notesController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String? selectedWarehouseId = isEntry ? 'warehouse' : 'counter';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isEntry ? 'Stok Girişi' : 'Stok Çıkışı'),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FutureBuilder<List<WarehouseModel>>(
                      future: _dbService.getWarehouses(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError ||
                            !snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          return const Text('Depo bilgisi alınamadı.');
                        }
                        final warehouses = snapshot.data!;
                        final validWarehouses = warehouses
                            .where(
                                (w) => w.id == 'warehouse' || w.id == 'counter')
                            .toList();

                        return DropdownButtonFormField<String>(
                          initialValue: selectedWarehouseId,
                          items: validWarehouses.map((warehouse) {
                            return DropdownMenuItem(
                                value: warehouse.id,
                                child: Text(warehouse.name));
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => selectedWarehouseId = value);
                            }
                          },
                          decoration:
                              const InputDecoration(labelText: 'İşlem Konumu'),
                          validator: (v) =>
                              v == null ? 'Lütfen depo seçin' : null,
                        );
                      },
                    ),
                    TextFormField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Miktar'),
                        validator: (v) => (v == null ||
                                v.isEmpty ||
                                double.tryParse(v) == null ||
                                double.parse(v) <= 0)
                            ? 'Geçerli miktar girin'
                            : null),
                    TextFormField(
                        controller: notesController,
                        decoration: const InputDecoration(
                            labelText: 'Not (İsteğe Bağlı)')),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('İptal')),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  if (selectedWarehouseId == null) return;

                  
                  final stockRepository = context.read<StockRepository>();
                  final quantity = double.parse(quantityController.text);

                  try {
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                    await stockRepository.performStockTransaction(
                      product: widget.product,
                      quantityChange: isEntry
                          ? quantity
                          : -quantity, 
                      type: isEntry
                          ? TransactionType.giris
                          : TransactionType.cikis,
                      warehouseId: selectedWarehouseId!,
                      notes: notesController.text.isNotEmpty
                          ? notesController.text
                          : null,
                      context: context, 
                    );
                    if (mounted) _showSuccessAnimation();
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('Hata: $e'),
                          backgroundColor: Colors.red));
                    }
                  }
                }
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    
    final userProvider = Provider.of<UserProvider>(context);
    final userRole = userProvider.user?.role;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.name),
        actions: [
          if (userRole == UserRole.admin || userRole == UserRole.depo)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          AddEditProductScreen(product: widget.product)),
                );
              },
            ),
          if (userRole == UserRole.admin || userRole == UserRole.depo)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _showDeleteConfirmationDialog,
              tooltip: 'Ürünü Sil',
            ),
        ],
      ),
      body: Column(
        
        children: [
          StreamBuilder<ProductModel?>(
            stream: _dbService.getProductStream(widget.product.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Card(
                    margin: EdgeInsets.all(8.0),
                    child: Center(
                        heightFactor: 5, child: CircularProgressIndicator()));
              }
              if (snapshot.hasError) {
                return Card(
                    margin: const EdgeInsets.all(8.0),
                    child: Center(
                        heightFactor: 5,
                        child: Text('Hata: ${snapshot.error}')));
              }
              if (!snapshot.hasData || snapshot.data == null) {
                return const Card(
                    margin: EdgeInsets.all(8.0),
                    child: Center(
                        heightFactor: 5, child: Text('Ürün bulunamadı.')));
              }
              final updatedProduct = snapshot.data!;
              final bool hasBarcode = updatedProduct.barcode != null &&
                  updatedProduct.barcode!.isNotEmpty;

              return Card(
                margin: const EdgeInsets.all(8.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(updatedProduct.name,
                          style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Text('Barkod: ${updatedProduct.barcode ?? '-'}'),
                      Text('Raf: ${updatedProduct.shelfInfo ?? '-'}'),
                      Text('Tedarikçi: ${updatedProduct.supplier ?? '-'}'),
                      Text(
                          'Alış Fiyatı: ${updatedProduct.purchasePrice?.toStringAsFixed(2) ?? '-'} TL'),
                      Text(
                          'Üretim Tarihi: ${updatedProduct.productionDate != null ? DateFormat('dd/MM/yyyy').format(updatedProduct.productionDate!) : '-'}'),
                      Text(
                          'SKT: ${updatedProduct.skt != null ? DateFormat('dd/MM/yyyy').format(updatedProduct.skt!) : '-'}'),
                      Text(
                          'Maks. Stok: ${updatedProduct.maxStockLevel?.toString() ?? '-'}'),
                      const SizedBox(height: 16),
                      Text('Toplam Stok: ${updatedProduct.totalStock}',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          if (userRole == UserRole.admin ||
                              userRole == UserRole.depo)
                            Expanded(
                                child: ElevatedButton.icon(
                                    onPressed: () => _showStockOperationDialog(
                                        isEntry: true),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Giriş Yap'),
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green))),
                          if (userRole == UserRole.admin ||
                              userRole == UserRole.depo)
                            const SizedBox(width: 8),
                          Expanded(
                              child: ElevatedButton.icon(
                                  onPressed: () =>
                                      _showStockOperationDialog(isEntry: false),
                                  icon: const Icon(Icons.remove),
                                  label: const Text('Çıkış Yap'),
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.print),
                        label: const Text('Barkodu Yazdır'),
                        onPressed: !hasBarcode
                            ? null
                            : () async {
                                try {
                                  await PlatformPdfService.printBarcode(
                                    productName: updatedProduct.name,
                                    barcodeData: updatedProduct.barcode!,
                                  );
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Barkod PDF\'i başarıyla oluşturuldu!'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            'Barkod PDF oluşturulurken hata: $e'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                      )
                    ],
                  ),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text('İşlem Geçmişi',
                style: Theme.of(context).textTheme.titleMedium),
          ),
          Expanded(
            child: StreamBuilder<List<TransactionModel>>(
              stream: Stream.periodic(const Duration(seconds: 5)).asyncMap(
                  (_) =>
                      _dbService.getTransactionsForProduct(widget.product.id)),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                      child:
                          Text('İşlem geçmişi yüklenemedi: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                      child:
                          Text('Bu ürün için işlem geçmişi bulunmamaktadır.'));
                }
                final transactions = snapshot.data!;
                final DateFormat formatter = DateFormat('dd/MM/yyyy HH:mm');
                return ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final trans = transactions[index];
                    final bool isEntry = trans.quantityChange > 0;
                    return ListTile(
                      leading: Icon(
                        isEntry ? Icons.arrow_upward : Icons.arrow_downward,
                        color: isEntry ? Colors.green : Colors.red,
                      ),
                      title: Text(
                          '${trans.type.name.toUpperCase()}: ${trans.quantityChange.abs()} (${trans.warehouseId})'),
                      subtitle: Text(formatter.format(trans.timestamp)),
                      trailing: Text('Yeni Stok: ${trans.newStockQuantity}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
