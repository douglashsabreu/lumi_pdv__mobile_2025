class SaleItem {
  final String productId;
  final String productName;
  final double unitPrice;
  final int quantity;
  final double? discountPercent;
  final double? discountValue;

  SaleItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    this.discountPercent,
    this.discountValue,
  });

  double get subtotal {
    final total = unitPrice * quantity;
    if (discountPercent != null) {
      return total * (1 - discountPercent! / 100);
    }
    if (discountValue != null) {
      return total - discountValue!;
    }
    return total;
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'discountPercent': discountPercent,
      'discountValue': discountValue,
    };
  }

  factory SaleItem.fromMap(Map<String, dynamic> map) {
    return SaleItem(
      productId: map['productId'] as String,
      productName: map['productName'] as String,
      unitPrice: (map['unitPrice'] as num).toDouble(),
      quantity: map['quantity'] as int,
      discountPercent: map['discountPercent'] as double?,
      discountValue: map['discountValue'] as double?,
    );
  }
}

