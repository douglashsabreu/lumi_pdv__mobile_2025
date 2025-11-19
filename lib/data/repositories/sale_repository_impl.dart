import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/models/sale.dart';
import '../../domain/repositories/sale_repository.dart';

class SaleRepositoryImpl implements SaleRepository {
  static const String _boxName = 'sales';

  Future<Box> get _box async => await Hive.openBox(_boxName);

  @override
  Future<List<Sale>> getAll() async {
    final box = await _box;
    final sales = <Sale>[];
    for (var key in box.keys) {
      final map = box.get(key) as Map<dynamic, dynamic>;
      sales.add(Sale.fromMap(Map<String, dynamic>.from(map)));
    }
    sales.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sales;
  }

  @override
  Future<List<Sale>> getByDateRange(DateTime start, DateTime end) async {
    final allSales = await getAll();
    return allSales.where((sale) {
      return sale.createdAt.isAfter(start.subtract(const Duration(days: 1))) &&
          sale.createdAt.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  @override
  Future<Sale?> getById(String id) async {
    final box = await _box;
    final map = box.get(id) as Map<dynamic, dynamic>?;
    if (map == null) return null;
    return Sale.fromMap(Map<String, dynamic>.from(map));
  }

  @override
  Future<void> save(Sale sale) async {
    final box = await _box;
    await box.put(sale.id, sale.toMap());
  }

  @override
  Future<double> getTotalSalesByMonth(DateTime month) async {
    final sales = await getAll();
    final monthStart = DateTime(month.year, month.month, 1);
    final monthEnd = DateTime(month.year, month.month + 1, 0, 23, 59, 59);
    
    final monthSales = sales.where((sale) {
      return sale.createdAt.isAfter(monthStart) &&
          sale.createdAt.isBefore(monthEnd);
    }).toList();

    double total = 0.0;
    for (final sale in monthSales) {
      total += sale.total;
    }
    return total;
  }

  @override
  Future<List<Sale>> getSalesLast7Days() async {
    final allSales = await getAll();
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    return allSales
        .where((sale) => sale.createdAt.isAfter(sevenDaysAgo))
        .toList();
  }
}

