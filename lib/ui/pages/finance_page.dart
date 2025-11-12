import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/finance_provider.dart';
import '../../providers/transaction_provider.dart';

/// Finance page showing financial reports and analytics
class FinancePage extends ConsumerWidget {
  const FinancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch transactionProvider to trigger rebuild when transactions change
    ref.watch(transactionProvider);

    final financeService = ref.watch(financeProvider);
    final todayReport = financeService.getDailyReport(DateTime.now());
    final now = DateTime.now();
    final monthlyReport = financeService.getMonthlyReport(now.year, now.month);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        children: [
          // Today's Report
          _ReportCard(
            title: 'Laporan Hari Ini',
            subtitle: DateFormatter.formatDate(DateTime.now()),
            children: [
              _ReportRow(
                  label: 'Total Penjualan',
                  value: CurrencyFormatter.format(todayReport.totalSales)),
              _ReportRow(
                  label: 'Total Keuntungan',
                  value: CurrencyFormatter.format(todayReport.totalProfit)),
              _ReportRow(
                  label: 'Transaksi',
                  value: '${todayReport.totalTransactions}'),
              _ReportRow(
                  label: 'Barang Terjual',
                  value: '${todayReport.totalItemsSold}'),
              _ReportRow(
                  label: 'Rata-rata Transaksi',
                  value: CurrencyFormatter.format(
                      todayReport.averageTransactionValue)),
            ],
          ),

          const SizedBox(height: AppTheme.spacingL),

          // Monthly Report
          _ReportCard(
            title: 'Laporan Bulan Ini',
            subtitle: '${_getMonthName(now.month)} ${now.year}',
            children: [
              _ReportRow(
                  label: 'Total Penjualan',
                  value: CurrencyFormatter.format(monthlyReport.totalSales)),
              _ReportRow(
                  label: 'Total Keuntungan',
                  value: CurrencyFormatter.format(monthlyReport.totalProfit)),
              _ReportRow(
                  label: 'Transaksi',
                  value: '${monthlyReport.totalTransactions}'),
            ],
          ),

          const SizedBox(height: AppTheme.spacingL),

          // Top Selling Products
          _TopProductsCard(financeService: financeService),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return months[month - 1];
  }
}

/// Report card widget
class _ReportCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const _ReportCard({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingM),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Report row widget
class _ReportRow extends StatelessWidget {
  final String label;
  final String value;

  const _ReportRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

/// Top selling products card
class _TopProductsCard extends StatelessWidget {
  final FinanceService financeService;

  const _TopProductsCard({required this.financeService});

  @override
  Widget build(BuildContext context) {
    final topProducts = financeService.getTopSellingProducts(limit: 5);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Produk Terlaris',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingM),
            if (topProducts.isEmpty)
              const Center(child: Text('Belum ada data'))
            else
              ...topProducts.map(
                (product) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(product.productName),
                  subtitle: Text(
                    'Terjual: ${product.totalQuantity == product.totalQuantity.toInt() ? product.totalQuantity.toInt() : product.totalQuantity} ${product.unit}',
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyFormatter.format(product.totalRevenue),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Profit: ${CurrencyFormatter.format(product.totalProfit)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.successColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
