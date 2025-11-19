import '../models/sale.dart';

abstract class SaleRepository {
  Future<List<Sale>> getAll();
  Future<List<Sale>> getByDateRange(DateTime start, DateTime end);
  Future<Sale?> getById(String id);
  Future<void> save(Sale sale);
  Future<double> getTotalSalesByMonth(DateTime month);
  Future<List<Sale>> getSalesLast7Days();
}

