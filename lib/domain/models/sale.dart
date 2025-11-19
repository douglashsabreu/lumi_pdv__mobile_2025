import 'sale_item.dart';

enum PaymentMethod {
  cash,
  card,
  pix,
}

class Sale {
  final String id;
  final List<SaleItem> items;
  final double total;
  final PaymentMethod paymentMethod;
  final double? receivedAmount;
  final double? change;
  final DateTime createdAt;

  Sale({
    required this.id,
    required this.items,
    required this.total,
    required this.paymentMethod,
    this.receivedAmount,
    this.change,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'items': items.map((item) => item.toMap()).toList(),
      'total': total,
      'paymentMethod': paymentMethod.name,
      'receivedAmount': receivedAmount,
      'change': change,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'] as String,
      items: (map['items'] as List)
          .map((item) => SaleItem.fromMap(item as Map<String, dynamic>))
          .toList(),
      total: (map['total'] as num).toDouble(),
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.name == map['paymentMethod'],
      ),
      receivedAmount: map['receivedAmount'] as double?,
      change: map['change'] as double?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}

