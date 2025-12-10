import 'package:flutter/material.dart';
import 'package:depom_cepte/core/models/category_model.dart';
import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/core/services/auth_service.dart';
import 'package:depom_cepte/core/models/user_model.dart';

class AddEditProductScreen extends StatefulWidget {
  final ProductModel? product;

  const AddEditProductScreen({super.key, this.product});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseService _databaseService = DatabaseService();
  final AuthService _authService = AuthService();

  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _warehouseStockController =
      TextEditingController();
  final TextEditingController _counterStockController = TextEditingController();
  final TextEditingController _criticalStockController =
      TextEditingController();
  final TextEditingController _maxStockController = TextEditingController();
  final TextEditingController _purchasePriceController =
      TextEditingController();
  final TextEditingController _salePriceController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final TextEditingController _supplierController = TextEditingController();
  final TextEditingController _shelfInfoController = TextEditingController();

  String? _selectedCategoryId;
  List<CategoryModel> _categories = [];
  UserModel? _currentUser;
  String? _currentBranchId;
  bool _isLoading = true;

  DateTime? _selectedSkt;
  DateTime? _selectedProductionDate;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      await _loadUserData();
      await _loadCategories();
      _initializeForm();

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Veri yüklenirken hata: $e')),
        );
      }
    }
  }

  Future<void> _loadUserData() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        _currentUser = await _databaseService.getUser(user.id);
        if (_currentUser != null) {
          _currentBranchId = _currentUser!.branchId;
        }
      }
    } catch (e) {
      throw Exception('Kullanıcı bilgileri yüklenirken hata: $e');
    }
  }

  Future<void> _loadCategories() async {
    try {
      if (_currentBranchId != null && _currentBranchId!.isNotEmpty) {
        final categories =
            await _databaseService.getCategoriesByBranch(_currentBranchId!);
        _categories = categories;
      } else {
        
        final categories = await _databaseService.getCategories();
        _categories = categories;
      }
    } catch (e) {
      throw Exception('Kategoriler yüklenirken hata: $e');
    }
  }

  void _initializeForm() {
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _barcodeController.text = widget.product!.barcode ?? '';
      _warehouseStockController.text =
          widget.product!.warehouseStock.toString();
      _counterStockController.text = widget.product!.counterStock.toString();
      _criticalStockController.text =
          widget.product!.criticalStockLevel.toString();
      _maxStockController.text =
          widget.product!.maxStockLevel?.toString() ?? '';
      _purchasePriceController.text =
          widget.product!.purchasePrice?.toString() ?? '';
      _salePriceController.text = widget.product!.salePrice?.toString() ?? '';
      _unitController.text = widget.product!.unit;
      _supplierController.text = widget.product!.supplier ?? '';
      _shelfInfoController.text = widget.product!.shelfInfo ?? '';
      _selectedCategoryId = widget.product!.categoryId;
      _selectedSkt = widget.product!.skt;
      _selectedProductionDate = widget.product!.productionDate;
    } else {
      _unitController.text = 'Adet';
    }
  }

  Future<void> _selectDate(BuildContext context, bool isSkt) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isSkt) {
          _selectedSkt = picked;
        } else {
          _selectedProductionDate = picked;
        }
      });
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    
    if (_currentBranchId == null || _currentBranchId!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Şube bilgisi bulunamadı. Lütfen tekrar giriş yapın.')),
        );
      }
      return;
    }

    
    if (_selectedCategoryId == null || _selectedCategoryId!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lütfen bir kategori seçin')),
        );
      }
      return;
    }

    try {
      final product = ProductModel(
        id: widget.product?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        barcode: _barcodeController.text.trim().isEmpty
            ? null
            : _barcodeController.text.trim(),
        categoryId: _selectedCategoryId!,
        branchId: _currentBranchId!, 
        imageUrl: widget.product?.imageUrl,
        lastUpdated: DateTime.now(),
        criticalStockLevel:
            double.tryParse(_criticalStockController.text) ?? 0.0,
        warehouseStock: double.tryParse(_warehouseStockController.text) ?? 0.0,
        counterStock: double.tryParse(_counterStockController.text) ?? 0.0,
        shelfInfo: _shelfInfoController.text.trim().isEmpty
            ? null
            : _shelfInfoController.text.trim(),
        unit: _unitController.text.trim(),
        skt: _selectedSkt,
        supplier: _supplierController.text.trim().isEmpty
            ? null
            : _supplierController.text.trim(),
        maxStockLevel: double.tryParse(_maxStockController.text),
        productionDate: _selectedProductionDate,
        purchasePrice: double.tryParse(_purchasePriceController.text),
        salePrice: double.tryParse(_salePriceController.text),
      );

      if (widget.product == null) {
        await _databaseService.addProduct(product);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ürün başarıyla eklendi')),
          );
        }
      } else {
        await _databaseService.updateProduct(product.id, product.toMap());
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ürün başarıyla güncellendi')),
          );
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ürün kaydedilirken hata: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.product == null ? 'Yeni Ürün Ekle' : 'Ürünü Düzenle'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveProduct,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Ürün Adı*',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ürün adı zorunludur';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    
                    TextFormField(
                      controller: _barcodeController,
                      decoration: const InputDecoration(
                        labelText: 'Barkod (Opsiyonel)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Kategori*',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem<String>(
                          value: '',
                          child: Text('Kategori Seçin'),
                        ),
                        ..._categories.map((category) {
                          return DropdownMenuItem<String>(
                            value: category.id,
                            child: Text(category.name),
                          );
                        })
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedCategoryId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Kategori seçimi zorunludur';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    
                    TextFormField(
                      controller: _warehouseStockController,
                      decoration: const InputDecoration(
                        labelText: 'Depo Stoku*',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Depo stoku zorunludur';
                        }
                        final numValue = double.tryParse(value);
                        if (numValue == null || numValue < 0) {
                          return 'Geçerli bir stok miktarı girin';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    
                    TextFormField(
                      controller: _counterStockController,
                      decoration: const InputDecoration(
                        labelText: 'Tezgah Stoku*',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Tezgah stoku zorunludur';
                        }
                        final numValue = double.tryParse(value);
                        if (numValue == null || numValue < 0) {
                          return 'Geçerli bir stok miktarı girin';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    
                    TextFormField(
                      controller: _criticalStockController,
                      decoration: const InputDecoration(
                        labelText: 'Kritik Stok Seviyesi*',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Kritik stok seviyesi zorunludur';
                        }
                        final numValue = double.tryParse(value);
                        if (numValue == null || numValue < 0) {
                          return 'Geçerli bir değer girin';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    
                    TextFormField(
                      controller: _maxStockController,
                      decoration: const InputDecoration(
                        labelText: 'Maksimum Stok Seviyesi (Opsiyonel)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    
                    TextFormField(
                      controller: _purchasePriceController,
                      decoration: const InputDecoration(
                        labelText: 'Alış Fiyatı (Opsiyonel)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    
                    TextFormField(
                      controller: _salePriceController,
                      decoration: const InputDecoration(
                        labelText: 'Satış Fiyatı (Opsiyonel)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    
                    TextFormField(
                      controller: _unitController,
                      decoration: const InputDecoration(
                        labelText: 'Birim*',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Birim zorunludur';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    
                    TextFormField(
                      controller: _supplierController,
                      decoration: const InputDecoration(
                        labelText: 'Tedarikçi (Opsiyonel)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    
                    TextFormField(
                      controller: _shelfInfoController,
                      decoration: const InputDecoration(
                        labelText: 'Raf Bilgisi (Opsiyonel)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedSkt == null
                                ? 'SKT Seçilmemiş'
                                : 'SKT: ${_selectedSkt!.day}/${_selectedSkt!.month}/${_selectedSkt!.year}',
                            style: TextStyle(
                              color: _selectedSkt == null
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => _selectDate(context, true),
                          child: const Text('SKT Seç'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedProductionDate == null
                                ? 'Üretim Tarihi Seçilmemiş'
                                : 'Üretim: ${_selectedProductionDate!.day}/${_selectedProductionDate!.month}/${_selectedProductionDate!.year}',
                            style: TextStyle(
                              color: _selectedProductionDate == null
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => _selectDate(context, false),
                          child: const Text('Üretim Tarihi Seç'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    
                    ElevatedButton(
                      onPressed: _saveProduct,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        backgroundColor: Theme.of(context).primaryColor,
                      ),
                      child: Text(
                        widget.product == null
                            ? 'Ürünü Ekle'
                            : 'Ürünü Güncelle',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    
                    if (_currentBranchId == null || _currentBranchId!.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          'Uyarı: Şube bilgisi bulunamadı. Ürün kaydedilemeyebilir.',
                          style: TextStyle(
                            color: Colors.orange[700],
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _warehouseStockController.dispose();
    _counterStockController.dispose();
    _criticalStockController.dispose();
    _maxStockController.dispose();
    _purchasePriceController.dispose();
    _salePriceController.dispose();
    _unitController.dispose();
    _supplierController.dispose();
    _shelfInfoController.dispose();
    super.dispose();
  }
}
