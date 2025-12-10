

import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/features/requisitions/screens/requisition_summary_screen.dart';
import 'package:depom_cepte/widgets/empty_state_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:depom_cepte/core/services/database_service.dart';

class CreateRequisitionScreen extends StatefulWidget {
  const CreateRequisitionScreen({super.key});

  @override
  State<CreateRequisitionScreen> createState() =>
      _CreateRequisitionScreenState();
}

class _CreateRequisitionScreenState extends State<CreateRequisitionScreen> {
  final _searchController = TextEditingController();
  final DatabaseService _dbService = DatabaseService();
  
  final Map<ProductModel, double> _requestCart = {};

  @override
  void initState() {
    super.initState();
    
    _refreshProducts();
  }

  Future<void> _refreshProducts() async {
    try {
      
      final products = await _dbService.getProducts();

      if (!kIsWeb) {
        final productsBox = Hive.box<ProductModel>('products');
        
        await productsBox.clear();
        for (final product in products) {
          await productsBox.put(product.id, product);
        }
      }

      setState(() {});
    } catch (e) {
      debugPrint('Ürünleri güncelleme hatası: $e');
    }
  }

  void _showQuantityDialog(BuildContext context, ProductModel product) {
    final quantityController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('${product.name} için miktar belirtin'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'İstek Miktarı',
                    suffixText: product.unit,
                  ),
                  autofocus: true,
                  validator: (v) => (v == null ||
                          v.isEmpty ||
                          double.tryParse(v) == null ||
                          double.parse(v) <= 0)
                      ? 'Geçerli bir miktar girin'
                      : null,
                ),
                const SizedBox(height: 8),
                Text(
                  'Mevcut Stok: ${product.totalStock} ${product.unit}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('İptal')),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  final quantity = double.parse(quantityController.text);
                  setState(() {
                    _requestCart[product] = quantity;
                  });
                  Navigator.pop(dialogContext); 

                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          '$quantity ${product.unit} ${product.name} sepete eklendi'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: const Text('Listeye Ekle'),
            ),
          ],
        );
      },
    );
  }

  void _removeFromCart(ProductModel product) {
    setState(() {
      _requestCart.remove(product);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} sepetten kaldırıldı'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Malzeme İste'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshProducts,
            tooltip: 'Ürünleri Yenile',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'İstenecek Ürünü Ara',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0)),
              ),
              onChanged: (value) => setState(() {}),
            ),
          ),

          
          if (_requestCart.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.blue.withValues(alpha: 0.1),
              child: Row(
                children: [
                  const Icon(Icons.shopping_cart, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    '${_requestCart.length} ürün seçildi',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RequisitionSummaryScreen(
                              requestCart: _requestCart),
                        ),
                      );
                    },
                    child: const Text('İsteği Tamamla →'),
                  ),
                ],
              ),
            ),
          ],

          Expanded(
            child: (kIsWeb)
                ? _buildOnlineProductList()
                : ValueListenableBuilder(
                    valueListenable:
                        Hive.box<ProductModel>('products').listenable(),
                    builder: (context, Box<ProductModel> box, _) {
                      final productList = box.values.toList();

                      if (productList.isEmpty) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const EmptyStateWidget(message: "Ürün bulunamadı"),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _refreshProducts,
                              child: const Text('Ürünleri Yenile'),
                            ),
                          ],
                        );
                      }

                      return _buildProductListView(productList);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: _requestCart.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        RequisitionSummaryScreen(requestCart: _requestCart),
                  ),
                );
              },
              label: Text('İsteği Tamamla (${_requestCart.length})'),
              icon: const Icon(Icons.shopping_cart_checkout),
            ),
    );
  }

  Widget _buildProductListView(List<ProductModel> productList) {
    final filteredList = productList.where((product) {
      final searchTerm = _searchController.text.toLowerCase();
      return product.name.toLowerCase().contains(searchTerm) ||
          (product.barcode?.toLowerCase().contains(searchTerm) ?? false);
    }).toList();

    if (filteredList.isEmpty) {
      return const EmptyStateWidget(message: "Aranan ürün bulunamadı");
    }

    return ListView.builder(
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        final product = filteredList[index];
        final isInCart = _requestCart.containsKey(product);
        final cartQuantity = _requestCart[product];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          color: isInCart
              ? Theme.of(context).primaryColor.withValues(alpha: 0.1)
              : null,
          child: ListTile(
            title: Text(product.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Depo Stoku: ${product.warehouseStock} ${product.unit}'),
                if (product.barcode != null && product.barcode!.isNotEmpty)
                  Text('Barkod: ${product.barcode}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            trailing: isInCart
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$cartQuantity ${product.unit}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline,
                            color: Colors.red, size: 20),
                        onPressed: () => _removeFromCart(product),
                        tooltip: 'Sepetten Kaldır',
                      ),
                    ],
                  )
                : IconButton(
                    icon: const Icon(Icons.add_circle_outline,
                        color: Colors.blue),
                    onPressed: () => _showQuantityDialog(context, product),
                    tooltip: 'Sepete Ekle',
                  ),
            onTap: () => _showQuantityDialog(context, product),
          ),
        );
      },
    );
  }

  
  Widget _buildOnlineProductList() {
    return FutureBuilder<List<ProductModel>>(
      future: _dbService.getProducts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Hata: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const EmptyStateWidget(message: "Ürün bulunamadı");
        }
        return _buildProductListView(snapshot.data!);
      },
    );
  }
}
