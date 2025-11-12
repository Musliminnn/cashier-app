import 'package:hive/hive.dart';

part 'transaction_item.g.dart';

/// TransactionItem model representing individual items in a transaction
/// Links products to transactions with quantity and pricing details
@HiveType(typeId: 2)
class TransactionItem extends HiveObject {
  /// Unique identifier for the transaction item
  @HiveField(0)
  String id;

  /// Reference to parent transaction ID
  @HiveField(1)
  String transactionId;

  /// Reference to product ID
  @HiveField(2)
  String productId;

  /// Product name (stored for historical data)
  @HiveField(3)
  String productName;

  /// Unit of measurement
  @HiveField(4)
  String unit;

  /// Quantity purchased
  @HiveField(5)
  double quantity;

  /// Unit price at the time of transaction
  @HiveField(6)
  double unitPrice;

  /// Subtotal (quantity * unitPrice)
  @HiveField(7)
  double subtotal;

  /// Purchase price at time of sale (for profit calculation)
  @HiveField(8)
  double purchasePrice;

  /// Created timestamp
  @HiveField(9)
  DateTime createdAt;

  TransactionItem({
    required this.id,
    required this.transactionId,
    required this.productId,
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
    required this.purchasePrice,
    required this.createdAt,
  });

  /// Calculate profit for this line item
  double get profit {
    return (unitPrice - purchasePrice) * quantity;
  }

  /// Calculate profit margin percentage for this item
  double get profitMargin {
    if (purchasePrice == 0) return 0;
    return ((unitPrice - purchasePrice) / purchasePrice) * 100;
  }

  /// Create a copy of transaction item with updated fields
  TransactionItem copyWith({
    String? id,
    String? transactionId,
    String? productId,
    String? productName,
    String? unit,
    double? quantity,
    double? unitPrice,
    double? subtotal,
    double? purchasePrice,
    DateTime? createdAt,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      unit: unit ?? this.unit,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      subtotal: subtotal ?? this.subtotal,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
