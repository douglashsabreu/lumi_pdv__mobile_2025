import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/product.dart';
import 'repositories_provider.dart';

final productsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.read(productRepositoryProvider);
  return repository.getAll();
});

final lowStockProductsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.read(productRepositoryProvider);
  return repository.getLowStockProducts();
});

final productSearchProvider = StateProvider<String>((ref) => '');

final filteredProductsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.read(productRepositoryProvider);
  final searchQuery = ref.watch(productSearchProvider);
  
  if (searchQuery.isEmpty) {
    return repository.getAll();
  }
  
  return repository.search(searchQuery);
});

