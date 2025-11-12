import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/transaction.dart';
import '../data/models/transaction_item.dart';
import '../data/db/database_helper.dart';
import '../core/constants/app_constants.dart';
import 'product_provider.dart';

const _uuid = Uuid();

/// Provider for managing sales transactions
/// Handles transaction creation, retrieval, and transaction items
final transactionProvider =
    StateNotifierProvider<TransactionNotifier, List<Transaction>>((ref) {
  return TransactionNotifier(ref);
});

/// TransactionNotifier handles all transaction-related state management
/// Integrates with ProductNotifier to update stock
class TransactionNotifier extends StateNotifier<List<Transaction>> {
  final Ref ref;

  TransactionNotifier(this.ref) : super([]) {
    loadTransactions();
  }

  final _transactionBox = DatabaseHelper.getTransactionBox();
  final _transactionItemBox = DatabaseHelper.getTransactionItemBox();

  /// Load all transactions from database
  void loadTransactions() {
    state = _transactionBox.values.toList()
      ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
  }

  /// Generate unique receipt number based on date and sequence
  String _generateReceiptNumber() {
    final now = DateTime.now();
    final dateStr = '${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';

    // Count today's transactions for sequence number
    final todayTransactions = state.where((t) {
      final tDate = t.transactionDate;
      return tDate.year == now.year &&
          tDate.month == now.month &&
          tDate.day == now.day;
    }).length;

    final sequence = (todayTransactions + 1).toString().padLeft(3, '0');
    return '${AppConstants.receiptPrefix}-$dateStr-$sequence';
  }

  /// Create new transaction with items
  Future<String> createTransaction({
    required List<TransactionItem> items,
    required double paymentAmount,
    String? notes,
  }) async {
    final now = DateTime.now();
    final transactionId = _uuid.v4();

    // Calculate totals
    final totalAmount = items.fold<double>(
      0,
      (sum, item) => sum + item.subtotal,
    );
    final changeAmount = paymentAmount - totalAmount;

    // Create transaction
    final transaction = Transaction(
      id: transactionId,
      receiptNumber: _generateReceiptNumber(),
      transactionDate: now,
      totalAmount: totalAmount,
      totalItems: items.length,
      paymentAmount: paymentAmount,
      changeAmount: changeAmount,
      notes: notes,
      createdAt: now,
    );

    // Save transaction
    await _transactionBox.put(transaction.id, transaction);

    // Save transaction items and update stock
    final productNotifier = ref.read(productProvider.notifier);
    for (final item in items) {
      final transactionItem = item.copyWith(
        transactionId: transactionId,
        createdAt: now,
      );
      await _transactionItemBox.put(transactionItem.id, transactionItem);

      // Reduce stock
      await productNotifier.reduceStock(item.productId, item.quantity);
    }

    loadTransactions();
    return transactionId;
  }

  /// Get transaction items for a specific transaction
  List<TransactionItem> getTransactionItems(String transactionId) {
    return _transactionItemBox.values
        .where((item) => item.transactionId == transactionId)
        .toList();
  }

  /// Get today's transactions
  List<Transaction> getTodayTransactions() {
    final now = DateTime.now();
    return state.where((t) {
      final tDate = t.transactionDate;
      return tDate.year == now.year &&
          tDate.month == now.month &&
          tDate.day == now.day;
    }).toList();
  }

  /// Get transactions for a specific date
  List<Transaction> getTransactionsByDate(DateTime date) {
    return state.where((t) {
      final tDate = t.transactionDate;
      return tDate.year == date.year &&
          tDate.month == date.month &&
          tDate.day == date.day;
    }).toList();
  }

  /// Get transactions within date range
  List<Transaction> getTransactionsByDateRange(
      DateTime startDate, DateTime endDate) {
    return state
        .where((t) =>
            t.transactionDate.isAfter(startDate) &&
            t.transactionDate.isBefore(endDate))
        .toList();
  }

  /// Calculate total sales for today
  double getTodaySales() {
    return getTodayTransactions()
        .fold<double>(0, (sum, t) => sum + t.totalAmount);
  }

  /// Calculate total sales for a specific date
  double getSalesByDate(DateTime date) {
    return getTransactionsByDate(date)
        .fold<double>(0, (sum, t) => sum + t.totalAmount);
  }
}
