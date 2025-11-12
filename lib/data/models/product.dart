import 'package:hive/hive.dart';

part 'product.g.dart';

/// Product model representing fruit/vegetable items in inventory
/// Stores product information including pricing and stock
@HiveType(typeId: 0)
class Product extends HiveObject {
  /// Unique identifier for the product
  @HiveField(0)
  String id;

  /// Product name (e.g., "Apel Malang", "Tomat")
  @HiveField(1)
  String name;

  /// Product type: "Fresh/Wet" or "Dry"
  @HiveField(2)
  String type;

  /// Unit of measurement (kg, pcs, bundle, pack, gram)
  @HiveField(3)
  String unit;

  /// Current stock quantity
  @HiveField(4)
  double stockQuantity;

  /// Purchase price per unit (buying price)
  @HiveField(5)
  double purchasePrice;

  /// Selling price per unit
  @HiveField(6)
  double sellingPrice;

  /// Created timestamp
  @HiveField(7)
  DateTime createdAt;

  /// Last updated timestamp
  @HiveField(8)
  DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.type,
    required this.unit,
    required this.stockQuantity,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Calculate profit margin percentage
  double get profitMargin {
    if (purchasePrice == 0) return 0;
    return ((sellingPrice - purchasePrice) / purchasePrice) * 100;
  }

  /// Calculate profit per unit
  double get profitPerUnit {
    return sellingPrice - purchasePrice;
  }

  /// Check if product is low in stock (less than 10 units)
  bool get isLowStock {
    return stockQuantity < 10;
  }

  /// Create a copy of product with updated fields
  Product copyWith({
    String? id,
    String? name,
    String? type,
    String? unit,
    double? stockQuantity,
    double? purchasePrice,
    double? sellingPrice,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      unit: unit ?? this.unit,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
