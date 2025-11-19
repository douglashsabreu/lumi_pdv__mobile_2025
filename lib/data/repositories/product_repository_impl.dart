import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/models/product.dart';
import '../../domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  static const String _boxName = 'products';

  Future<Box> get _box async => await Hive.openBox(_boxName);

  @override
  Future<List<Product>> getAll() async {
    final box = await _box;
    final products = <Product>[];
    for (var key in box.keys) {
      final map = box.get(key) as Map<dynamic, dynamic>;
      products.add(Product.fromMap(Map<String, dynamic>.from(map)));
    }
    return products;
  }

  @override
  Future<Product?> getById(String id) async {
    final box = await _box;
    final map = box.get(id) as Map<dynamic, dynamic>?;
    if (map == null) return null;
    return Product.fromMap(Map<String, dynamic>.from(map));
  }

  @override
  Future<Product?> getByBarcode(String barcode) async {
    final products = await getAll();
    try {
      return products.firstWhere((p) => p.barcode == barcode);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<Product>> search(String query) async {
    final products = await getAll();
    final lowerQuery = query.toLowerCase();
    return products.where((product) {
      return product.name.toLowerCase().contains(lowerQuery) ||
          (product.barcode?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  @override
  Future<List<Product>> getLowStockProducts() async {
    final products = await getAll();
    return products.where((p) => p.isLowStock).toList();
  }

  @override
  Future<void> save(Product product) async {
    final box = await _box;
    await box.put(product.id, product.toMap());
  }

  @override
  Future<void> delete(String id) async {
    final box = await _box;
    await box.delete(id);
  }
}

