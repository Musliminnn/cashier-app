import 'package:hive/hive.dart';

part 'transaction.g.dart';

/// Transaction model representing a sale transaction
/// Contains transaction header information
@HiveType(typeId: 1)
class Transaction extends HiveObject {
  /// Unique identifier for the transaction
  @HiveField(0)
  String id;

  /// Receipt number (e.g., INV-20231215-001)
  @HiveField(1)
  String receiptNumber;

  /// Transaction date and time
  @HiveField(2)
  DateTime transactionDate;

  /// Total amount of transaction
  @HiveField(3)
  double totalAmount;

  /// Total items count in this transaction
  @HiveField(4)
  int totalItems;

  /// Payment received from customer
  @HiveField(5)
  double paymentAmount;

  /// Change returned to customer
  @HiveField(6)
  double changeAmount;

  /// Notes or remarks for this transaction
  @HiveField(7)
  String? notes;

  /// Created timestamp
  @HiveField(8)
  DateTime createdAt;

  Transaction({
    required this.id,
    required this.receiptNumber,
    required this.transactionDate,
    required this.totalAmount,
    required this.totalItems,
    required this.paymentAmount,
    required this.changeAmount,
    this.notes,
    required this.createdAt,
  });

  /// Check if payment is sufficient
  bool get isPaymentSufficient {
    return paymentAmount >= totalAmount;
  }

  /// Create a copy of transaction with updated fields
  Transaction copyWith({
    String? id,
    String? receiptNumber,
    DateTime? transactionDate,
    double? totalAmount,
    int? totalItems,
    double? paymentAmount,
    double? changeAmount,
    String? notes,
    DateTime? createdAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      transactionDate: transactionDate ?? this.transactionDate,
      totalAmount: totalAmount ?? this.totalAmount,
      totalItems: totalItems ?? this.totalItems,
      paymentAmount: paymentAmount ?? this.paymentAmount,
      changeAmount: changeAmount ?? this.changeAmount,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
