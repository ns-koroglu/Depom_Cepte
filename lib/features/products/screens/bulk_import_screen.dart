import 'dart:io';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'package:depom_cepte/core/models/category_model.dart';
import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/core/services/auth_service.dart';
import 'package:depom_cepte/widgets/loading_widget.dart';

class BulkImportScreen extends StatefulWidget {
  const BulkImportScreen({super.key});

  @override
  State<BulkImportScreen> createState() => _BulkImportScreenState();
}

class _BulkImportScreenState extends State<BulkImportScreen> {
  final DatabaseService _dbService = DatabaseService();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  String _feedbackMessage = '';
  String? _currentBranchId;

  
  Future<String> _generateUniqueBarcode(int index) async {
    String barcode;
    bool isUnique = false;
    int attempt = 0;

    while (!isUnique && attempt < 10) {
      barcode = 'BULK-${DateTime.now().millisecondsSinceEpoch}-$index-$attempt';

      
      final existingProduct = await _dbService.getProductsByBarcode(barcode);
      if (existingProduct == null) {
        return barcode;
      }

      attempt++;
      await Future.delayed(const Duration(milliseconds: 1));
    }

    
    return 'BULK-${const Uuid().v4()}';
  }

  
  Future<Set<String>> _getAllExistingBarcodes() async {
    final products = await _dbService.getProducts();
    return Set<String>.from(
        products.map((p) => p.barcode ?? '').where((b) => b.isNotEmpty));
  }

  Future<void> _loadBranchId() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final userData = await _dbService.getUser(user.id);
        if (userData != null) {
          _currentBranchId = userData.branchId;
        }
      }
    } catch (e) {
      debugPrint('Branch ID yüklenirken hata: $e');
    }
  }

  Future<void> _pickAndProcessExcel() async {
    setState(() {
      _isLoading = true;
      _feedbackMessage = 'Dosya işleniyor, lütfen bekleyin...';
    });

    try {
      await _loadBranchId();

      if (_currentBranchId == null || _currentBranchId!.isEmpty) {
        setState(() {
          _isLoading = false;
          _feedbackMessage =
              'Hata: Şube bilgisi bulunamadı. Lütfen tekrar giriş yapın.';
        });
        return;
      }

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );

      if (result == null) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _feedbackMessage = 'Dosya seçilmedi.';
          });
        }
        return;
      }

      final List<int> bytes;
      if (kIsWeb) {
        bytes = result.files.single.bytes!;
      } else {
        final file = File(result.files.single.path!);
        bytes = await file.readAsBytes();
      }

      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables[excel.tables.keys.first]!;

      final categories = await _dbService.getCategories();
      final categoryMap = {
        for (var category in categories)
          category.name.toLowerCase(): category.id
      };

      
      final existingBarcodes = await _getAllExistingBarcodes();
      final usedBarcodesInImport = <String>{};

      int newProductCount = 0;
      int skippedProducts = 0;

      for (int i = 1; i < sheet.maxRows; i++) {
        final row = sheet.row(i);

        final productName = row[0]?.value?.toString().trim();
        String? barcode = row[1]?.value?.toString().trim();
        final categoryName = row[2]?.value?.toString().trim();
        final stockQuantity =
            double.tryParse(row[3]?.value?.toString() ?? '0') ?? 0.0;
        final criticalStock =
            double.tryParse(row[4]?.value?.toString() ?? '0') ?? 0.0;
        final unit = row[5]?.value?.toString().trim() ?? 'Adet';
        final supplier = row[6]?.value?.toString().trim();
        final maxStock = double.tryParse(row[7]?.value?.toString() ?? '');
        final productionDate =
            DateTime.tryParse(row[8]?.value?.toString() ?? '');
        final purchasePrice = double.tryParse(row[9]?.value?.toString() ?? '');

        if (productName == null || productName.isEmpty) {
          skippedProducts++;
          continue;
        }

        if (categoryName == null || categoryName.isEmpty) {
          _feedbackMessage =
              '$i. satır: Kategori adı boş, ürün atlandı - $productName';
          skippedProducts++;
          continue;
        }

        
        if (barcode != null && barcode.isNotEmpty) {
          if (existingBarcodes.contains(barcode) ||
              usedBarcodesInImport.contains(barcode)) {
            _feedbackMessage =
                '$i. satır: Barkod zaten kullanılıyor - $barcode, yeni barkod atanıyor';
            barcode = await _generateUniqueBarcode(i);
          }
          usedBarcodesInImport.add(barcode);
        } else {
          
          barcode = await _generateUniqueBarcode(i);
          usedBarcodesInImport.add(barcode);
        }

        String categoryId;
        if (categoryMap.containsKey(categoryName.toLowerCase())) {
          categoryId = categoryMap[categoryName.toLowerCase()]!;
        } else {
          final newCategoryModel = CategoryModel(
            id: const Uuid().v4(),
            name: categoryName.trim(),
            branchId: _currentBranchId!, 
          );
          final createdCategory =
              await _dbService.addCategory(newCategoryModel);
          categoryId = createdCategory.id;
          categoryMap[categoryName.toLowerCase()] = categoryId;
        }

        final newProduct = ProductModel(
          id: const Uuid().v4(),
          name: productName,
          barcode: barcode,
          categoryId: categoryId,
          branchId: _currentBranchId!, 
          warehouseStock: stockQuantity,
          criticalStockLevel: criticalStock,
          lastUpdated: DateTime.now(),
          unit: unit,
          supplier: supplier,
          maxStockLevel: maxStock,
          productionDate: productionDate,
          purchasePrice: purchasePrice,
        );

        await _dbService.addProduct(newProduct);
        newProductCount++;

        
        if (newProductCount % 10 == 0 && mounted) {
          setState(() {
            _feedbackMessage = '$newProductCount ürün işlendi...';
          });
        }
      }

      if (mounted) {
        setState(() {
          _feedbackMessage = '$newProductCount adet ürün başarıyla eklendi!';
          if (skippedProducts > 0) {
            _feedbackMessage += ', $skippedProducts ürün atlandı';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _feedbackMessage = 'Bir hata oluştu: $e';
        });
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Excel\'den Toplu Ürün Ekle'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _isLoading
              ? LoadingWidget(message: _feedbackMessage)
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.cloud_upload_outlined,
                        size: 100, color: Colors.grey),
                    const SizedBox(height: 24),
                    Text(
                      'Excel Dosya Formatı',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'İlk satır başlık olmalı ve sütunlar şu sırayla olmalıdır:\nUrunAdi, Barkod, KategoriAdi, MevcutStok, KritikStok, Birim, Tedarikci, MaxStok, UretimTarihi (YYYY-AA-GG), AlisFiyati\n\nNot: Barkod boş bırakılırsa otomatik benzersiz barkod atanacaktır.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _pickAndProcessExcel,
                      icon: const Icon(Icons.attach_file),
                      label: const Text('Excel Dosyası Seç (.xlsx)'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_feedbackMessage.isNotEmpty)
                      Text(_feedbackMessage,
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center),
                  ],
                ),
        ),
      ),
    );
  }
}
