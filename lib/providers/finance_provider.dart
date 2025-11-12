import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/transaction.dart';
import '../data/models/transaction_item.dart';
import '../data/db/database_helper.dart';

/// Provider for financial reports and analytics
/// Provides profit calculations, sales summaries, and reports
final financeProvider = Provider<FinanceService>((ref) {
  return FinanceService();
});

/// FinanceService handles all financial calculations and reporting
class FinanceService {
  final _transactionBox = DatabaseHelper.getTransactionBox();
  final _transactionItemBox = DatabaseHelper.getTransactionItemBox();

  /// Calculate total sales for date range
  double calculateTotalSales(DateTime startDate, DateTime endDate) {
    final transactions = _transactionBox.values.where((t) {
      return t.transactionDate.isAfter(startDate) &&
          t.transactionDate.isBefore(endDate);
    });

    return transactions.fold<double>(0, (sum, t) => sum + t.totalAmount);
  }

  /// Calculate total profit for date range
  double calculateTotalProfit(DateTime startDate, DateTime endDate) {
    final transactions = _transactionBox.values.where((t) {
      return t.transactionDate.isAfter(startDate) &&
          t.transactionDate.isBefore(endDate);
    });

    double totalProfit = 0;
    for (final transaction in transactions) {
      final items = _transactionItemBox.values
          .where((item) => item.transactionId == transaction.id);

      for (final item in items) {
        totalProfit += item.profit;
      }
    }

    return totalProfit;
  }

  /// Get daily report for a specific date
  DailyReport getDailyReport(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final transactions = _transactionBox.values.where((t) {
      return t.transactionDate.isAfter(startOfDay) &&
          t.transactionDate.isBefore(endOfDay);
    }).toList();

    final totalSales =
        transactions.fold<double>(0, (sum, t) => sum + t.totalAmount);
    final totalTransactions = transactions.length;

    double totalProfit = 0;
    int totalItemsSold = 0;

    for (final transaction in transactions) {
      final items = _transactionItemBox.values
          .where((item) => item.transactionId == transaction.id);

      for (final item in items) {
        totalProfit += item.profit;
        totalItemsSold += item.quantity.toInt();
      }
    }

    return DailyReport(
      date: date,
      totalSales: totalSales,
      totalProfit: totalProfit,
      totalTransactions: totalTransactions,
      totalItemsSold: totalItemsSold,
      averageTransactionValue:
          totalTransactions > 0 ? totalSales / totalTransactions : 0,
    );
  }

  /// Get weekly report (last 7 days)
  WeeklyReport getWeeklyReport() {
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 7));

    final dailyReports = <DailyReport>[];
    for (int i = 0; i < 7; i++) {
      final date = startDate.add(Duration(days: i));
      dailyReports.add(getDailyReport(date));
    }

    final totalSales =
        dailyReports.fold<double>(0, (sum, report) => sum + report.totalSales);
    final totalProfit = dailyReports.fold<double>(
        0, (sum, report) => sum + report.totalProfit);
    final totalTransactions = dailyReports.fold<int>(
        0, (sum, report) => sum + report.totalTransactions);

    return WeeklyReport(
      startDate: startDate,
      endDate: now,
      dailyReports: dailyReports,
      totalSales: totalSales,
      totalProfit: totalProfit,
      totalTransactions: totalTransactions,
    );
  }

  /// Get monthly report
  MonthlyReport getMonthlyReport(int year, int month) {
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59);

    final totalSales = calculateTotalSales(startDate, endDate);
    final totalProfit = calculateTotalProfit(startDate, endDate);

    final transactions = _transactionBox.values.where((t) {
      return t.transactionDate.isAfter(startDate) &&
          t.transactionDate.isBefore(endDate);
    }).toList();

    return MonthlyReport(
      year: year,
      month: month,
      totalSales: totalSales,
      totalProfit: totalProfit,
      totalTransactions: transactions.length,
    );
  }

  /// Get top selling products
  List<ProductSales> getTopSellingProducts({int limit = 10}) {
    final productSalesMap = <String, ProductSales>{};

    for (final item in _transactionItemBox.values) {
      if (productSalesMap.containsKey(item.productId)) {
        final existing = productSalesMap[item.productId]!;
        productSalesMap[item.productId] = ProductSales(
          productId: item.productId,
          productName: item.productName,
          unit: item.unit,
          totalQuantity: existing.totalQuantity + item.quantity,
          totalRevenue: existing.totalRevenue + item.subtotal,
          totalProfit: existing.totalProfit + item.profit,
        );
      } else {
        productSalesMap[item.productId] = ProductSales(
          productId: item.productId,
          productName: item.productName,
          unit: item.unit,
          totalQuantity: item.quantity,
          totalRevenue: item.subtotal,
          totalProfit: item.profit,
        );
      }
    }

    final productSales = productSalesMap.values.toList()
      ..sort((a, b) => b.totalQuantity.compareTo(a.totalQuantity));

    return productSales.take(limit).toList();
  }
}

/// Daily report model
class DailyReport {
  final DateTime date;
  final double totalSales;
  final double totalProfit;
  final int totalTransactions;
  final int totalItemsSold;
  final double averageTransactionValue;

  DailyReport({
    required this.date,
    required this.totalSales,
    required this.totalProfit,
    required this.totalTransactions,
    required this.totalItemsSold,
    required this.averageTransactionValue,
  });
}

/// Weekly report model
class WeeklyReport {
  final DateTime startDate;
  final DateTime endDate;
  final List<DailyReport> dailyReports;
  final double totalSales;
  final double totalProfit;
  final int totalTransactions;

  WeeklyReport({
    required this.startDate,
    required this.endDate,
    required this.dailyReports,
    required this.totalSales,
    required this.totalProfit,
    required this.totalTransactions,
  });
}

/// Monthly report model
class MonthlyReport {
  final int year;
  final int month;
  final double totalSales;
  final double totalProfit;
  final int totalTransactions;

  MonthlyReport({
    required this.year,
    required this.month,
    required this.totalSales,
    required this.totalProfit,
    required this.totalTransactions,
  });
}

/// Product sales statistics model
class ProductSales {
  final String productId;
  final String productName;
  final String unit;
  final double totalQuantity;
  final double totalRevenue;
  final double totalProfit;

  ProductSales({
    required this.productId,
    required this.productName,
    required this.unit,
    required this.totalQuantity,
    required this.totalRevenue,
    required this.totalProfit,
  });
}
