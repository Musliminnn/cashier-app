import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/transaction_provider.dart';
import '../../data/db/database_helper.dart';

/// Receipt preview page
/// Shows transaction receipt details
class ReceiptPreviewPage extends ConsumerWidget {
  final String transactionId;

  const ReceiptPreviewPage({
    super.key,
    required this.transactionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transaction =
        DatabaseHelper.getTransactionBox().get(transactionId);
    final items = ref
        .read(transactionProvider.notifier)
        .getTransactionItems(transactionId);

    if (transaction == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Struk')),
        body: const Center(child: Text('Transaksi tidak ditemukan')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Struk Pembayaran'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Implement share receipt
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fitur berbagi akan segera hadir')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            margin: const EdgeInsets.all(AppTheme.spacingM),
            padding: const EdgeInsets.all(AppTheme.spacingL),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Store Header
                Text(
                  AppConstants.appName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTheme.spacingS),
                const Text(
                  'Terima kasih atas pembelian Anda',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: AppTheme.spacingL),

                // Divider
                const Divider(),
                const SizedBox(height: AppTheme.spacingM),

                // Transaction Info
                _InfoRow(
                  label: 'No. Struk',
                  value: transaction.receiptNumber,
                ),
                _InfoRow(
                  label: 'Tanggal',
                  value: DateFormatter.formatDateTime(
                      transaction.transactionDate),
                ),
                const SizedBox(height: AppTheme.spacingM),
                const Divider(),
                const SizedBox(height: AppTheme.spacingM),

                // Items
                ...items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.productName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${item.quantity} ${item.unit} x ${CurrencyFormatter.format(item.unitPrice)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              CurrencyFormatter.format(item.subtotal),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const Divider(),
                const SizedBox(height: AppTheme.spacingM),

                // Totals
                _TotalRow(
                  label: 'Subtotal',
                  value: CurrencyFormatter.format(transaction.totalAmount),
                ),
                const SizedBox(height: AppTheme.spacingS),
                _TotalRow(
                  label: 'Total',
                  value: CurrencyFormatter.format(transaction.totalAmount),
                  isBold: true,
                ),
                const SizedBox(height: AppTheme.spacingM),
                const Divider(),
                const SizedBox(height: AppTheme.spacingM),

                // Payment
                _TotalRow(
                  label: 'Tunai',
                  value: CurrencyFormatter.format(transaction.paymentAmount),
                ),
                const SizedBox(height: AppTheme.spacingS),
                _TotalRow(
                  label: 'Kembalian',
                  value: CurrencyFormatter.format(transaction.changeAmount),
                  isBold: true,
                ),

                const SizedBox(height: AppTheme.spacingL),
                const Divider(),
                const SizedBox(height: AppTheme.spacingM),

                // Footer
                const Text(
                  'Terima kasih telah berbelanja',
                  style: TextStyle(fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Semoga puas dengan pelayanan kami',
                  style: TextStyle(fontSize: 12),
                  textAlign: TextAlign.center,
                ),

                if (transaction.notes != null &&
                    transaction.notes!.isNotEmpty) ...[
                  const SizedBox(height: AppTheme.spacingM),
                  const Divider(),
                  const SizedBox(height: AppTheme.spacingM),
                  Text(
                    'Catatan: ${transaction.notes}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: ElevatedButton(
          onPressed: () {
            Navigator.popUntil(context, (route) => route.isFirst);
          },
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
          ),
          child: const Text('Selesai'),
        ),
      ),
    );
  }
}

/// Info row widget
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

/// Total row widget
class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _TotalRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
