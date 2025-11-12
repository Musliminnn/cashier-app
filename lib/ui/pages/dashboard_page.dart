import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/finance_provider.dart';

/// Dashboard page showing sales summary and analytics
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionProvider);
    final products = ref.watch(productProvider);
    final financeService = ref.watch(financeProvider);

    final todayTransactions = ref
        .read(transactionProvider.notifier)
        .getTodayTransactions();
    final todaySales =
        ref.read(transactionProvider.notifier).getTodaySales();
    final dailyReport = financeService.getDailyReport(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(transactionProvider.notifier).loadTransactions();
              ref.read(productProvider.notifier).loadProducts();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(transactionProvider.notifier).loadTransactions();
          ref.read(productProvider.notifier).loadProducts();
        },
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          children: [
            // Today's Summary Cards
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'Total Penjualan',
                    value: CurrencyFormatter.format(todaySales),
                    icon: Icons.attach_money,
                    color: AppTheme.successColor,
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: _SummaryCard(
                    title: 'Transaksi',
                    value: '${todayTransactions.length}',
                    icon: Icons.receipt,
                    color: AppTheme.infoColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'Keuntungan',
                    value: CurrencyFormatter.format(dailyReport.totalProfit),
                    icon: Icons.trending_up,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: _SummaryCard(
                    title: 'Produk',
                    value: '${products.length}',
                    icon: Icons.inventory_2,
                    color: AppTheme.warningColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppTheme.spacingL),

            // Low Stock Alert
            _LowStockSection(products: products),

            const SizedBox(height: AppTheme.spacingL),

            // Recent Transactions
            _RecentTransactionsSection(transactions: todayTransactions),
          ],
        ),
      ),
    );
  }
}

/// Summary card widget for displaying key metrics
class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const Spacer(),
              ],
            ),
            const SizedBox(height: AppTheme.spacingS),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingXS),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Section showing products with low stock
class _LowStockSection extends ConsumerWidget {
  final List products;

  const _LowStockSection({required this.products});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lowStockProducts =
        ref.read(productProvider.notifier).getLowStockProducts();

    if (lowStockProducts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber, color: AppTheme.warningColor),
                const SizedBox(width: AppTheme.spacingS),
                Text(
                  'Stok Menipis',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            ...lowStockProducts.take(3).map(
                  (product) => Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(product.name),
                        ),
                        Text(
                          '${product.stockQuantity.toInt()} ${product.unit}',
                          style: const TextStyle(
                            color: AppTheme.warningColor,
                            fontWeight: FontWeight.bold,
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

/// Section showing recent transactions
class _RecentTransactionsSection extends StatelessWidget {
  final List transactions;

  const _RecentTransactionsSection({required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Transaksi Hari Ini',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingM),
            if (transactions.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppTheme.spacingL),
                  child: Text('Belum ada transaksi hari ini'),
                ),
              )
            else
              ...transactions.take(5).map(
                    (transaction) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor:
                            AppTheme.primaryColor.withOpacity(0.1),
                        child: const Icon(Icons.receipt,
                            color: AppTheme.primaryColor),
                      ),
                      title: Text(transaction.receiptNumber),
                      subtitle: Text(
                          '${transaction.totalItems} items'),
                      trailing: Text(
                        CurrencyFormatter.format(transaction.totalAmount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
