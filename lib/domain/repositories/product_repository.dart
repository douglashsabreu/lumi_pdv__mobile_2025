import '../models/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getAll();
  Future<Product?> getById(String id);
  Future<Product?> getByBarcode(String barcode);
  Future<List<Product>> search(String query);
  Future<List<Product>> getLowStockProducts();
  Future<void> save(Product product);
  Future<void> delete(String id);
}

