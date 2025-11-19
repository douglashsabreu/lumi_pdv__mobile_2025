import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/sale.dart';
import '../../domain/models/sale_item.dart';
import '../../domain/repositories/sale_repository.dart';
import '../../domain/repositories/product_repository.dart';
import 'repositories_provider.dart';

final salesProvider = FutureProvider<List<Sale>>((ref) async {
  final repository = ref.read(saleRepositoryProvider);
  return repository.getAll();
});

final salesLast7DaysProvider = FutureProvider<List<Sale>>((ref) async {
  final repository = ref.read(saleRepositoryProvider);
  return repository.getSalesLast7Days();
});

final monthlySalesProvider = FutureProvider<double>((ref) async {
  final repository = ref.read(saleRepositoryProvider);
  return repository.getTotalSalesByMonth(DateTime.now());
});

final currentSaleItemsProvider = StateProvider<List<SaleItem>>((ref) => []);

final currentSaleTotalProvider = Provider<double>((ref) {
  final items = ref.watch(currentSaleItemsProvider);
  return items.fold(0.0, (sum, item) => sum + item.subtotal);
});

final saleNotifierProvider = StateNotifierProvider<SaleNotifier, bool>((ref) {
  return SaleNotifier(
    ref.read(saleRepositoryProvider),
    ref.read(productRepositoryProvider),
  );
});

class SaleNotifier extends StateNotifier<bool> {
  final SaleRepository _saleRepository;
  final ProductRepository _productRepository;

  SaleNotifier(this._saleRepository, this._productRepository) : super(false);

  Future<bool> finalizeSale({
    required List<SaleItem> items,
    required PaymentMethod paymentMethod,
    double? receivedAmount,
  }) async {
    state = true;
    try {
      final sale = Sale(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        items: items,
        total: items.fold(0.0, (sum, item) => sum + item.subtotal),
        paymentMethod: paymentMethod,
        receivedAmount: receivedAmount,
        change: receivedAmount != null
            ? receivedAmount - items.fold(0.0, (sum, item) => sum + item.subtotal)
            : null,
        createdAt: DateTime.now(),
      );

      for (final item in items) {
        final product = await _productRepository.getById(item.productId);
        if (product != null) {
          final updatedProduct = product.copyWith(
            stock: product.stock - item.quantity,
            updatedAt: DateTime.now(),
          );
          await _productRepository.save(updatedProduct);
        }
      }

      await _saleRepository.save(sale);
      state = false;
      return true;
    } catch (e) {
      state = false;
      return false;
    }
  }
}

