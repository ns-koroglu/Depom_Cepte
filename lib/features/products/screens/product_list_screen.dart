import 'package:depom_cepte/core/models/category_model.dart';
import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/models/user_model.dart';
import 'package:depom_cepte/core/providers/user_provider.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/features/products/screens/add_edit_product_screen.dart';
import 'package:depom_cepte/features/products/screens/bulk_import_screen.dart';
import 'package:depom_cepte/features/products/screens/product_detail_screen.dart';
import 'package:depom_cepte/features/products/screens/price_update_screen.dart';
import 'package:depom_cepte/widgets/empty_state_widget.dart';
import 'package:depom_cepte/widgets/loading_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';


enum ProductSortOption { none, sktAsc, stockAsc, costDesc }


class ProductFilters {
  String? categoryId;
  bool showOnlyCriticalStock;
  ProductSortOption sortOption;

  ProductFilters({
    this.categoryId,
    this.showOnlyCriticalStock = false,
    this.sortOption = ProductSortOption.none,
  });

  void clear() {
    categoryId = null;
    showOnlyCriticalStock = false;
    sortOption = ProductSortOption.none;
  }

  bool get isAnyFilterActive =>
      categoryId != null ||
      showOnlyCriticalStock ||
      sortOption != ProductSortOption.none;
}

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final dbService = DatabaseService();
  final _searchController = TextEditingController();
  final _filters = ProductFilters();

  bool _isSelectionMode = false;
  final Set<String> _selectedProductIds = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedProductIds.clear();
    });
  }

  void _updatePrices() async {
    if (_selectedProductIds.isEmpty) return;

    final productsBox = Hive.box<ProductModel>('products');
    final selectedProducts = _selectedProductIds
        .map((id) => productsBox.get(id))
        .where((product) => product != null)
        .cast<ProductModel>()
        .toList();

    if (selectedProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seçilen ürünler bulunamadı'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => PriceUpdateScreen(
          selectedProducts: selectedProducts,
        ),
      ),
    );

    if (result == true) {
      _exitSelectionMode();
    }
  }

  Future<void> _confirmBulkDelete() async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${_selectedProductIds.length} Ürünü Sil'),
        content: const Text(
            'Seçili ürünleri kalıcı olarak silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () async {
              try {
                await dbService
                    .deleteProductsInBatch(_selectedProductIds.toList());
                if (mounted) {
                  Navigator.pop(context);
                  _exitSelectionMode();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Seçili ürünler silindi.'),
                        backgroundColor: Colors.green),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Hata: $e'), backgroundColor: Colors.red));
                }
              }
            },
            child: const Text('SİL'),
          )
        ],
      ),
    );
  }

  AppBar _buildSelectionAppBar() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final canUpdatePrices = userProvider.user?.role == UserRole.admin ||
        userProvider.user?.role == UserRole.depo;

    return AppBar(
      leading: IconButton(
          icon: const Icon(Icons.close), onPressed: _exitSelectionMode),
      title: Text('${_selectedProductIds.length} ürün seçildi'),
      actions: [
        if (canUpdatePrices)
          IconButton(
            icon: const Icon(Icons.attach_money),
            onPressed: _updatePrices,
            tooltip: 'Fiyatları Güncelle',
          ),
        IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _confirmBulkDelete,
            tooltip: 'Seçilenleri Sil')
      ],
    );
  }

  AppBar _buildNormalAppBar(UserProvider userProvider) {
    return AppBar(
      title: const Text('Ürünler'),
      actions: [
        IconButton(
          icon: Icon(Icons.filter_list,
              color: _filters.isAnyFilterActive ? Colors.amber : null),
          onPressed: _showFilterAndSortBottomSheet,
          tooltip: 'Filtrele ve Sırala',
        ),
        if (userProvider.user?.role == UserRole.admin ||
            userProvider.user?.role == UserRole.depo)
          IconButton(
            icon: const Icon(Icons.upload_file),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const BulkImportScreen())),
            tooltip: 'Excel\'den Toplu Ekle',
          ),
      ],
    );
  }

  void _showFilterAndSortBottomSheet() {
    final currentUser = Provider.of<UserProvider>(context, listen: false).user;
    final currentBranchId = currentUser?.branchId;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              padding: const EdgeInsets.all(16.0),
              child: Wrap(
                runSpacing: 16,
                children: [
                  Text('Filtrele ve Sırala',
                      style: Theme.of(context).textTheme.titleLarge),
                  
                  FutureBuilder<List<CategoryModel>>(
                    future: currentBranchId != null
                        ? dbService.getCategoriesByBranch(currentBranchId)
                        : dbService.getCategories(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox.shrink();
                      final categories = snapshot.data!;
                      return DropdownButtonFormField<String>(
                        initialValue: _filters.categoryId,
                        hint: const Text('Kategoriye Göre Filtrele'),
                        items: categories
                            .map((cat) => DropdownMenuItem(
                                value: cat.id, child: Text(cat.name)))
                            .toList(),
                        onChanged: (value) =>
                            setModalState(() => _filters.categoryId = value),
                      );
                    },
                  ),
                  
                  SwitchListTile(
                    title: const Text('Sadece Kritik Stoktakileri Göster'),
                    value: _filters.showOnlyCriticalStock,
                    onChanged: (value) => setModalState(
                        () => _filters.showOnlyCriticalStock = value),
                  ),
                  
                  DropdownButtonFormField<ProductSortOption>(
                    initialValue: _filters.sortOption,
                    decoration: const InputDecoration(labelText: 'Sırala'),
                    items: const [
                      DropdownMenuItem(
                          value: ProductSortOption.none,
                          child: Text("Sıralama Yok")),
                      DropdownMenuItem(
                          value: ProductSortOption.sktAsc,
                          child: Text("SKT'ye Göre (Yaklaşanlar Üstte)")),
                      DropdownMenuItem(
                          value: ProductSortOption.stockAsc,
                          child: Text("Stok Miktarına Göre (Azalanlar Üstte)")),
                      DropdownMenuItem(
                          value: ProductSortOption.costDesc,
                          child: Text("Birim Maliyete Göre (Pahalılar Üstte)")),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => _filters.sortOption = value);
                      }
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() => _filters.clear());
                          setModalState(() => _filters.clear());
                        },
                        child: const Text('Filtreyi Temizle'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {});
                          Navigator.pop(context);
                        },
                        child: const Text('Uygula'),
                      ),
                    ],
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final currentBranchId = userProvider.user?.branchId;

    return Scaffold(
      appBar: _isSelectionMode
          ? _buildSelectionAppBar()
          : _buildNormalAppBar(userProvider),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() {}),
              decoration: InputDecoration(
                  labelText: 'Ürün Ara',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0))),
            ),
          ),
          Expanded(
            child: kIsWeb
                ? _buildOnlineList(currentBranchId)
                : _buildOfflineFirstList(currentBranchId),
          ),
        ],
      ),
      floatingActionButton: _isSelectionMode
          ? null
          : ((userProvider.user?.role == UserRole.admin ||
                  userProvider.user?.role == UserRole.depo)
              ? FloatingActionButton(
                  heroTag: "addProductButton",
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AddEditProductScreen())),
                  tooltip: 'Yeni Ürün Ekle',
                  child: const Icon(Icons.add),
                )
              : null),
    );
  }

  List<ProductModel> _applyFiltersAndSorting(List<ProductModel> productList) {
    List<ProductModel> filteredList = List.from(productList);

    
    if (_searchController.text.isNotEmpty) {
      filteredList = filteredList.where((product) {
        return product.name
            .toLowerCase()
            .contains(_searchController.text.toLowerCase());
      }).toList();
    }
    
    if (_filters.categoryId != null) {
      filteredList = filteredList
          .where((p) => p.categoryId == _filters.categoryId)
          .toList();
    }
    
    if (_filters.showOnlyCriticalStock) {
      filteredList = filteredList
          .where((p) => p.totalStock <= p.criticalStockLevel)
          .toList();
    }

    
    switch (_filters.sortOption) {
      case ProductSortOption.sktAsc:
        filteredList.sort((a, b) {
          if (a.skt == null && b.skt == null) return 0;
          if (a.skt == null) return 1;
          if (b.skt == null) return -1;
          return a.skt!.compareTo(b.skt!);
        });
        break;
      case ProductSortOption.stockAsc:
        filteredList.sort((a, b) => a.totalStock.compareTo(b.totalStock));
        break;
      case ProductSortOption.costDesc:
        filteredList.sort((a, b) {
          final priceA = a.purchasePrice ?? 0.0;
          final priceB = b.purchasePrice ?? 0.0;
          return priceB.compareTo(priceA);
        });
        break;
      case ProductSortOption.none:
    }

    return filteredList;
  }

  Widget _buildOfflineFirstList(String? currentBranchId) {
    return Column(
      children: [
        StreamBuilder<List<ProductModel>>(
          
          stream: currentBranchId != null
              ? dbService.getProductsStream(branchId: currentBranchId)
              : dbService.getProductsStream(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              final productsFromDb = snapshot.data!;
              final productsBox = Hive.box<ProductModel>('products');
              final Map<String, ProductModel> productMap = {
                for (var p in productsFromDb) p.id: p
              };
              productsBox.putAll(productMap);
            }
            return const SizedBox.shrink();
          },
        ),
        Expanded(
          child: ValueListenableBuilder(
            valueListenable: Hive.box<ProductModel>('products').listenable(),
            builder: (context, Box<ProductModel> box, _) {
              final productList = box.values.toList();
              return _buildProductListView(productList);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOnlineList(String? currentBranchId) {
    
    return StreamBuilder<List<ProductModel>>(
      stream: currentBranchId != null
          ? dbService.getProductsStream(branchId: currentBranchId)
          : dbService.getProductsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget();
        }
        if (snapshot.hasError) {
          return Center(child: Text("Hata: ${snapshot.error}"));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const EmptyStateWidget(message: "Ürün bulunamadı.");
        }
        final productList = snapshot.data!;
        return _buildProductListView(productList);
      },
    );
  }

  Widget _buildProductListView(List<ProductModel> productList) {
    final filteredAndSortedList = _applyFiltersAndSorting(productList);
    if (filteredAndSortedList.isEmpty) {
      return const EmptyStateWidget(message: "Filtreye uygun ürün bulunamadı.");
    }

    return ListView.builder(
      itemCount: filteredAndSortedList.length,
      itemBuilder: (context, index) {
        final product = filteredAndSortedList[index];
        final isSelected = _selectedProductIds.contains(product.id);

        return Card(
          color: isSelected
              ? Theme.of(context).primaryColor.withOpacity(0.2)
              : null,
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            leading: _isSelectionMode
                ? Checkbox(
                    value: isSelected,
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          _selectedProductIds.add(product.id);
                        } else {
                          _selectedProductIds.remove(product.id);
                        }
                      });
                    },
                  )
                : null,
            title: Text(product.name),
            subtitle:
                Text('Toplam Stok: ${product.totalStock} ${product.unit}'),
            onLongPress: () {
              if (!_isSelectionMode &&
                  (Provider.of<UserProvider>(context, listen: false)
                              .user
                              ?.role ==
                          UserRole.admin ||
                      Provider.of<UserProvider>(context, listen: false)
                              .user
                              ?.role ==
                          UserRole.depo)) {
                setState(() {
                  _isSelectionMode = true;
                  _selectedProductIds.add(product.id);
                });
              }
            },
            onTap: () {
              if (_isSelectionMode) {
                setState(() {
                  if (isSelected) {
                    _selectedProductIds.remove(product.id);
                  } else {
                    _selectedProductIds.add(product.id);
                  }
                });
              } else {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            ProductDetailScreen(product: product)));
              }
            },
          ),
        );
      },
    );
  }
}
