class Product {
  final String id;
  final String name;
  final String? barcode;
  final double price;
  final int stock;
  final int minimumStock;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    this.barcode,
    required this.price,
    required this.stock,
    required this.minimumStock,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isLowStock => stock <= minimumStock;

  Product copyWith({
    String? id,
    String? name,
    String? barcode,
    double? price,
    int? stock,
    int? minimumStock,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      minimumStock: minimumStock ?? this.minimumStock,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'barcode': barcode,
      'price': price,
      'stock': stock,
      'minimumStock': minimumStock,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String,
      name: map['name'] as String,
      barcode: map['barcode'] as String?,
      price: (map['price'] as num).toDouble(),
      stock: map['stock'] as int,
      minimumStock: map['minimumStock'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }
}

