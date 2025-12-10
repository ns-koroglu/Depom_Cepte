

import 'package:depom_cepte/core/models/product_model.dart';
import 'package:depom_cepte/core/models/transaction_model.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:depom_cepte/widgets/empty_state_widget.dart';
import 'package:depom_cepte/widgets/error_state_widget.dart';
import 'package:depom_cepte/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final DatabaseService dbService = DatabaseService();
  late Future<Map<String, ProductModel>> _productMapFuture;

  DateTimeRange? _selectedDateRange;
  TransactionType? _selectedTransactionType;

  @override
  void initState() {
    super.initState();
    _productMapFuture = _getProductMap();
  }

  Future<Map<String, ProductModel>> _getProductMap() async {
    final productSnapshot = await dbService.getProducts();
    return {for (var product in productSnapshot) product.id: product};
  }

  void _refreshData() {
    setState(() {
      _productMapFuture = _getProductMap();
    });
  }

  @override
  Widget build(BuildContext context) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tüm İşlem Geçmişi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
            tooltip: 'Filtrele',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Yenile',
          ),
        ],
      ),
      body: FutureBuilder<Map<String, ProductModel>>(
        future: _productMapFuture,
        builder: (context, productMapSnapshot) {
          if (productMapSnapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Ürün bilgileri yükleniyor...');
          }
          if (productMapSnapshot.hasError) {
            return ErrorStateWidget(
              message: 'Ürün bilgileri alınamadı.\n${productMapSnapshot.error}',
              onRetry: _refreshData,
            );
          }

          final productMap = productMapSnapshot.data ?? {};

          return StreamBuilder<List<TransactionModel>>(
            stream: Stream.periodic(const Duration(seconds: 2))
                .asyncMap((_) => dbService.getAllTransactions()),
            builder: (context, transactionSnapshot) {
              if (transactionSnapshot.connectionState ==
                      ConnectionState.waiting &&
                  !productMapSnapshot.hasData) {
                return const LoadingWidget(message: 'İşlemler yükleniyor...');
              }
              if (transactionSnapshot.hasError) {
                return ErrorStateWidget(
                  message: 'İşlemler alınamadı.\n${transactionSnapshot.error}',
                  onRetry: _refreshData,
                );
              }
              if (!transactionSnapshot.hasData ||
                  transactionSnapshot.data!.isEmpty) {
                return const EmptyStateWidget(
                    message: 'Hiç işlem kaydı bulunmuyor.');
              }

              List<TransactionModel> transactions = transactionSnapshot.data!;

              if (_selectedDateRange != null) {
                transactions = transactions.where((doc) {
                  final timestamp = doc.timestamp;
                  
                  final endDate = DateTime(
                      _selectedDateRange!.end.year,
                      _selectedDateRange!.end.month,
                      _selectedDateRange!.end.day,
                      23,
                      59,
                      59);
                  return timestamp.isAfter(_selectedDateRange!.start) &&
                      timestamp.isBefore(endDate);
                }).toList();
              }
              if (_selectedTransactionType != null) {
                transactions = transactions
                    .where((doc) => doc.type == _selectedTransactionType)
                    .toList();
              }

              if (transactions.isEmpty) {
                return const EmptyStateWidget(
                    message: "Filtreye uygun işlem bulunamadı.");
              }

              return ListView.builder(
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final trans = transactions[index];
                  final bool isEntry = trans.quantityChange > 0;
                  final product = productMap[trans.productId];
                  final productName = product?.name ?? 'Silinmiş Ürün';
                  final productBarcode = product?.barcode ?? '-';

                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: ListTile(
                      leading: Icon(
                        isEntry ? Icons.arrow_upward : Icons.arrow_downward,
                        color: isEntry ? Colors.green : Colors.red,
                      ),
                      title: Text(productName),
                      subtitle: Text(
                          "Barkod: $productBarcode\nTarih: ${formatter.format(trans.timestamp)}"),
                      trailing: Text(
                        '${isEntry ? "+" : ""}${trans.quantityChange}',
                        style: TextStyle(
                          color: isEntry ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('İşlemleri Filtrele'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      title: const Text('Tarih Aralığı'),
                      subtitle: Text(_selectedDateRange == null
                          ? 'Seçilmedi'
                          : '${DateFormat('dd/MM/yy').format(_selectedDateRange!.start)} - ${DateFormat('dd/MM/yy').format(_selectedDateRange!.end)}'),
                      onTap: () async {
                        final dateRange = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(const Duration(
                              days: 1)), 
                        );
                        if (dateRange != null) {
                          setDialogState(() {
                            _selectedDateRange = dateRange;
                          });
                        }
                      },
                    ),
                    DropdownButtonFormField<TransactionType?>(
                      initialValue: _selectedTransactionType,
                      hint: const Text('İşlem Türü (Tümü)'),
                      items: [
                        const DropdownMenuItem(
                            value: null, child: Text("Tümü")),
                        ...TransactionType.values.map((type) {
                          return DropdownMenuItem(
                              value: type, child: Text(type.name));
                        })
                      ],
                      onChanged: (type) {
                        setDialogState(() {
                          _selectedTransactionType = type;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedDateRange = null;
                      _selectedTransactionType = null;
                    });
                    Navigator.pop(context);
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
            );
          },
        );
      },
    );
  }
}
