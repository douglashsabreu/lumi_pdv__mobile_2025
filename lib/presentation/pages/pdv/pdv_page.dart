import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/product_provider.dart';
import '../../providers/sale_provider.dart';
import '../../../domain/models/product.dart';
import '../../../domain/models/sale_item.dart';
import '../../../domain/models/sale.dart';

class PDVPage extends ConsumerStatefulWidget {
  const PDVPage({super.key});

  @override
  ConsumerState<PDVPage> createState() => _PDVPageState();
}

class _PDVPageState extends ConsumerState<PDVPage> {
  final _searchController = TextEditingController();
  PaymentMethod _selectedPaymentMethod = PaymentMethod.cash;
  final _receivedAmountController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _receivedAmountController.dispose();
    super.dispose();
  }

  void _addProductToSale(Product product) {
    final currentItems = ref.read(currentSaleItemsProvider);
    final existingIndex = currentItems.indexWhere(
      (item) => item.productId == product.id,
    );

    if (existingIndex >= 0) {
      final existingItem = currentItems[existingIndex];
      final updatedItems = List<SaleItem>.from(currentItems);
      updatedItems[existingIndex] = SaleItem(
        productId: existingItem.productId,
        productName: existingItem.productName,
        unitPrice: existingItem.unitPrice,
        quantity: existingItem.quantity + 1,
        discountPercent: existingItem.discountPercent,
        discountValue: existingItem.discountValue,
      );
      ref.read(currentSaleItemsProvider.notifier).state = updatedItems;
    } else {
      final newItem = SaleItem(
        productId: product.id,
        productName: product.name,
        unitPrice: product.price,
        quantity: 1,
      );
      ref.read(currentSaleItemsProvider.notifier).state = [
        ...currentItems,
        newItem,
      ];
    }
  }

  void _removeItem(int index) {
    final currentItems = ref.read(currentSaleItemsProvider);
    final updatedItems = List<SaleItem>.from(currentItems);
    updatedItems.removeAt(index);
    ref.read(currentSaleItemsProvider.notifier).state = updatedItems;
  }

  void _updateQuantity(int index, int quantity) {
    if (quantity <= 0) {
      _removeItem(index);
      return;
    }
    final currentItems = ref.read(currentSaleItemsProvider);
    final updatedItems = List<SaleItem>.from(currentItems);
    final item = updatedItems[index];
    updatedItems[index] = SaleItem(
      productId: item.productId,
      productName: item.productName,
      unitPrice: item.unitPrice,
      quantity: quantity,
      discountPercent: item.discountPercent,
      discountValue: item.discountValue,
    );
    ref.read(currentSaleItemsProvider.notifier).state = updatedItems;
  }

  Future<void> _finalizeSale() async {
    final items = ref.read(currentSaleItemsProvider);
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione produtos à venda')),
      );
      return;
    }

    double? receivedAmount;
    if (_selectedPaymentMethod == PaymentMethod.cash) {
      final total = ref.read(currentSaleTotalProvider);
      receivedAmount = double.tryParse(_receivedAmountController.text);
      if (receivedAmount == null || receivedAmount < total) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Valor recebido inválido')),
        );
        return;
      }
    }

    final saleNotifier = ref.read(saleNotifierProvider.notifier);
    final success = await saleNotifier.finalizeSale(
      items: items,
      paymentMethod: _selectedPaymentMethod,
      receivedAmount: receivedAmount,
    );

    if (success && mounted) {
      ref.read(currentSaleItemsProvider.notifier).state = [];
      _receivedAmountController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Venda realizada com sucesso!')),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao finalizar venda')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(filteredProductsProvider);
    final saleItems = ref.watch(currentSaleItemsProvider);
    final total = ref.watch(currentSaleTotalProvider);

    ref.read(productSearchProvider.notifier).state = _searchController.text;

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Buscar produto',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.qr_code_scanner),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Leitor de código de barras em desenvolvimento'),
                          ),
                        );
                      },
                    ),
                  ),
                  onChanged: (value) {
                    ref.read(productSearchProvider.notifier).state = value;
                  },
                ),
              ),
              Expanded(
                child: productsAsync.when(
                  data: (products) {
                    if (products.isEmpty) {
                      return const Center(
                        child: Text('Nenhum produto encontrado'),
                      );
                    }
                    return ListView.builder(
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return ListTile(
                          title: Text(product.name),
                          subtitle: Text(
                            'R\$ ${product.price.toStringAsFixed(2)} | Estoque: ${product.stock}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () => _addProductToSale(product),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(
                    child: Text('Erro: $error'),
                  ),
                ),
              ),
            ],
          ),
        ),
        const VerticalDivider(),
        Expanded(
          flex: 1,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'Itens da Venda',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: saleItems.isEmpty
                    ? const Center(child: Text('Nenhum item adicionado'))
                    : ListView.builder(
                        itemCount: saleItems.length,
                        itemBuilder: (context, index) {
                          final item = saleItems[index];
                          return ListTile(
                            title: Text(item.productName),
                            subtitle: Text(
                              'R\$ ${item.unitPrice.toStringAsFixed(2)} x ${item.quantity}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove),
                                  onPressed: () => _updateQuantity(
                                    index,
                                    item.quantity - 1,
                                  ),
                                ),
                                Text('${item.quantity}'),
                                IconButton(
                                  icon: const Icon(Icons.add),
                                  onPressed: () => _updateQuantity(
                                    index,
                                    item.quantity + 1,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => _removeItem(index),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Total: R\$ ${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButton<PaymentMethod>(
                      value: _selectedPaymentMethod,
                      items: PaymentMethod.values.map((method) {
                        return DropdownMenuItem(
                          value: method,
                          child: Text(_getPaymentMethodLabel(method)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedPaymentMethod = value;
                          });
                        }
                      },
                    ),
                    if (_selectedPaymentMethod == PaymentMethod.cash) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: _receivedAmountController,
                        decoration: const InputDecoration(
                          labelText: 'Valor recebido',
                          prefixText: 'R\$ ',
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                      ),
                      Builder(
                        builder: (context) {
                          final received = double.tryParse(_receivedAmountController.text) ?? 0;
                          final change = received > total ? received - total : 0.0;
                          if (_receivedAmountController.text.isNotEmpty && received > 0) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                'Troco: R\$ ${change.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ],
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _finalizeSale,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Finalizar Venda'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getPaymentMethodLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return 'Dinheiro';
      case PaymentMethod.card:
        return 'Cartão';
      case PaymentMethod.pix:
        return 'PIX';
    }
  }
}

