import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/product_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../data/models/transaction_item.dart';
import '../../data/models/product.dart';
import 'receipt_preview_page.dart';

const _uuid = Uuid();

/// Currency input formatter for thousands separator
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Remove all non-digit characters
    final numericValue = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (numericValue.isEmpty) {
      return const TextEditingValue();
    }

    // Format with thousands separator
    final number = int.parse(numericValue);
    final formatted = number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Transaction page for creating new sales
class TransactionPage extends ConsumerStatefulWidget {
  const TransactionPage({super.key});

  @override
  ConsumerState<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends ConsumerState<TransactionPage> {
  final List<TransactionItem> _cartItems = [];
  final TextEditingController _paymentController = TextEditingController();

  double get _totalAmount {
    return _cartItems.fold<double>(0, (sum, item) => sum + item.subtotal);
  }

  @override
  void dispose() {
    _paymentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi Baru'),
        actions: [
          if (_cartItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _clearCart,
            ),
        ],
      ),
      body: Column(
        children: [
          // Product selection
          Expanded(
            flex: 4,
            child: products.isEmpty
                ? const Center(child: Text('Tidak ada produk'))
                : LayoutBuilder(
                    builder: (context, constraints) {
                      // Calculate columns based on screen width
                      int crossAxisCount;
                      double childAspectRatio;

                      if (constraints.maxWidth < 600) {
                        // Mobile: 2 columns
                        crossAxisCount = 2;
                        childAspectRatio = 0.85;
                      } else if (constraints.maxWidth < 900) {
                        // Tablet: 3 columns
                        crossAxisCount = 3;
                        childAspectRatio = 0.9;
                      } else {
                        // Desktop: 4 columns
                        crossAxisCount = 4;
                        childAspectRatio = 0.95;
                      }

                      return GridView.builder(
                        key: const PageStorageKey('product_grid'),
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          childAspectRatio: childAspectRatio,
                          crossAxisSpacing: AppTheme.spacingM,
                          mainAxisSpacing: AppTheme.spacingM,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          final cartItem = _cartItems.firstWhere(
                            (item) => item.productId == product.id,
                            orElse: () => TransactionItem(
                              id: '',
                              transactionId: '',
                              productId: '',
                              productName: '',
                              unit: '',
                              quantity: 0,
                              unitPrice: 0,
                              subtotal: 0,
                              purchasePrice: 0,
                              createdAt: DateTime.now(),
                            ),
                          );
                          final currentQuantity = cartItem.productId.isEmpty
                              ? 0.0
                              : cartItem.quantity.toDouble();

                          return _ProductCard(
                            product: product,
                            currentQuantity: currentQuantity,
                            onTap: () =>
                                _showQuantityInput(product, currentQuantity),
                          );
                        },
                      );
                    },
                  ),
          ),

          // Payment section
          Flexible(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                border: Border(
                  top: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                color: Colors.white,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(_totalAmount),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    ElevatedButton(
                      onPressed: _cartItems.isEmpty ? null : _showCartSummary,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: const Text('Lanjutkan'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _updateProductQuantity(Product product, double quantity) {
    if (quantity > product.stockQuantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Stok tersedia: ${product.stockQuantity.toInt()}')),
      );
      return;
    }

    final existingIndex = _cartItems.indexWhere(
      (item) => item.productId == product.id,
    );

    setState(() {
      if (quantity <= 0) {
        if (existingIndex >= 0) {
          _cartItems.removeAt(existingIndex);
        }
      } else if (existingIndex >= 0) {
        _cartItems[existingIndex] = _cartItems[existingIndex].copyWith(
          quantity: quantity,
          subtotal: quantity * product.sellingPrice,
        );
      } else {
        _cartItems.add(
          TransactionItem(
            id: _uuid.v4(),
            transactionId: '',
            productId: product.id,
            productName: product.name,
            unit: product.unit,
            quantity: quantity,
            unitPrice: product.sellingPrice,
            subtotal: quantity * product.sellingPrice,
            purchasePrice: product.purchasePrice,
            createdAt: DateTime.now(),
          ),
        );
      }
    });
  }

  void _clearCart() {
    setState(() {
      _cartItems.clear();
    });
  }

  void _showCartSummary() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _CartSummaryBottomSheet(
        cartItems: _cartItems,
        totalAmount: _totalAmount,
        onProcessPayment: _processPayment,
      ),
    );
  }

  Future<void> _showQuantityInput(
      Product product, double currentQuantity) async {
    final result = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _QuantityInputBottomSheet(
        product: product,
        currentQuantity: currentQuantity,
        onConfirm: (quantity) {
          Navigator.pop(context, quantity);
        },
      ),
    );

    // Update quantity only after bottom sheet is completely dismissed
    if (result != null && mounted) {
      // Add a small delay to ensure bottom sheet is fully dismissed
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted) {
        _updateProductQuantity(product, result);
      }
    }
  }

  Future<void> _processPayment() async {
    if (!mounted) return;

    final payment = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _PaymentBottomSheet(totalAmount: _totalAmount),
    );

    if (!mounted) return;

    if (payment != null && payment >= _totalAmount) {
      try {
        final transactionId =
            await ref.read(transactionProvider.notifier).createTransaction(
                  items: _cartItems,
                  paymentAmount: payment,
                );

        if (!mounted) return;

        // Show receipt
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ReceiptPreviewPage(transactionId: transactionId),
          ),
        );

        if (!mounted) return;

        // Clear cart
        _clearCart();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi berhasil!')),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}

/// Product card for selection with quantity control
class _ProductCard extends StatelessWidget {
  final Product product;
  final double currentQuantity;
  final VoidCallback onTap;

  const _ProductCard({
    required this.product,
    required this.currentQuantity,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOutOfStock = product.stockQuantity <= 0;
    final bool hasQuantity = currentQuantity > 0;

    return InkWell(
      onTap: isOutOfStock ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: hasQuantity ? 4 : 1,
        color: hasQuantity ? Colors.blue.shade50 : Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product icon and name with badge
              Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        Icons.shopping_bag,
                        size: 32,
                        color:
                            isOutOfStock ? Colors.grey : AppTheme.primaryColor,
                      ),
                      // Badge indicator if product is in cart
                      if (hasQuantity)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryColor,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: Center(
                              child: Text(
                                currentQuantity == currentQuantity.toInt()
                                    ? currentQuantity.toInt().toString()
                                    : currentQuantity.toString(),
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Price and stock
              Text(
                CurrencyFormatter.format(product.sellingPrice),
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isOutOfStock
                    ? 'Stok habis'
                    : 'Stok: ${product.stockQuantity.toInt()} ${product.unit}',
                style: TextStyle(
                  fontSize: 12,
                  color: isOutOfStock ? Colors.red : Colors.grey,
                ),
              ),

              // Tap indicator
              if (!isOutOfStock && !hasQuantity)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Tap untuk tambah',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.primaryColor,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quantity input bottom sheet for product selection
class _QuantityInputBottomSheet extends StatefulWidget {
  final Product product;
  final double currentQuantity;
  final Function(double) onConfirm;

  const _QuantityInputBottomSheet({
    required this.product,
    required this.currentQuantity,
    required this.onConfirm,
  });

  @override
  State<_QuantityInputBottomSheet> createState() =>
      _QuantityInputBottomSheetState();
}

class _QuantityInputBottomSheetState extends State<_QuantityInputBottomSheet> {
  late TextEditingController _quantityController;
  late double _quantity;

  @override
  void initState() {
    super.initState();
    _quantity = widget.currentQuantity;
    _quantityController = TextEditingController(
      text: _quantity > 0 ? _formatQuantity(_quantity) : '',
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  String _formatQuantity(double quantity) {
    if (quantity == quantity.toInt()) {
      return quantity.toInt().toString();
    }
    return quantity.toString();
  }

  void _increment() {
    if (_quantity + 1 <= widget.product.stockQuantity) {
      setState(() {
        _quantity += 1;
        _quantityController.text = _formatQuantity(_quantity);
      });
    }
  }

  void _decrement() {
    if (_quantity > 0) {
      setState(() {
        // If quantity is less than 1, set to 0; otherwise decrement by 1
        if (_quantity < 1) {
          _quantity = 0;
        } else {
          _quantity -= 1;
        }
        _quantityController.text =
            _quantity > 0 ? _formatQuantity(_quantity) : '';
      });
    }
  }

  void _addFraction(double fraction) {
    final newQuantity = _quantity + fraction;
    if (newQuantity <= widget.product.stockQuantity) {
      setState(() {
        _quantity = newQuantity;
        _quantityController.text = _formatQuantity(_quantity);
      });
    }
  }

  void _onQuantityTextChanged(String value) {
    final quantity = double.tryParse(value) ?? 0;
    if (quantity >= 0 && quantity <= widget.product.stockQuantity) {
      setState(() {
        _quantity = quantity;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: Row(
              children: [
                const Icon(
                  Icons.shopping_cart_outlined,
                  color: AppTheme.primaryColor,
                  size: 28,
                ),
                const SizedBox(width: AppTheme.spacingS),
                const Text(
                  'Atur Jumlah',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product information
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.shopping_bag,
                          size: 40,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingM),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.product.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              CurrencyFormatter.format(
                                  widget.product.sellingPrice),
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Stok: ${widget.product.stockQuantity.toInt()} ${widget.product.unit}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppTheme.spacingXL),

                  // Quantity control section
                  Text(
                    'Jumlah (${widget.product.unit})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingM),

                  // Main quantity input with +/- buttons
                  Row(
                    children: [
                      // Minus button
                      Material(
                        color: _quantity > 0
                            ? AppTheme.primaryColor
                            : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: _quantity > 0 ? _decrement : null,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.remove,
                              color: _quantity > 0 ? Colors.white : Colors.grey,
                              size: 28,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: AppTheme.spacingM),

                      // Quantity input field
                      Expanded(
                        child: TextField(
                          controller: _quantityController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            hintText: '0',
                            hintStyle: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 20,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppTheme.primaryColor,
                                width: 2,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppTheme.primaryColor,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          onChanged: _onQuantityTextChanged,
                          onTap: () {
                            _quantityController.selection = TextSelection(
                              baseOffset: 0,
                              extentOffset: _quantityController.text.length,
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: AppTheme.spacingM),

                      // Plus button
                      Material(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: _increment,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Quick fraction buttons for kg products
                  if (widget.product.unit == 'kg') ...[
                    const SizedBox(height: AppTheme.spacingL),
                    const Text(
                      'Pilih Cepat',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                    Row(
                      children: [
                        Expanded(
                          child: _FractionButton(
                            label: '¼ kg',
                            value: 0.25,
                            onTap: () => _addFraction(0.25),
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingS),
                        Expanded(
                          child: _FractionButton(
                            label: '½ kg',
                            value: 0.5,
                            onTap: () => _addFraction(0.5),
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingS),
                        Expanded(
                          child: _FractionButton(
                            label: '¾ kg',
                            value: 0.75,
                            onTap: () => _addFraction(0.75),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: AppTheme.spacingXL),

                  // Subtotal
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacingM),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Subtotal',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(
                              _quantity * widget.product.sellingPrice),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Footer with action buttons
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // Remove/Clear button
                  if (_quantity > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          widget.onConfirm(0);
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: const BorderSide(color: AppTheme.errorColor),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.delete_outline,
                                color: AppTheme.errorColor),
                            SizedBox(width: 8),
                            Text(
                              'Hapus',
                              style: TextStyle(color: AppTheme.errorColor),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_quantity > 0) const SizedBox(width: AppTheme.spacingM),

                  // Confirm button
                  Expanded(
                    flex: _quantity > 0 ? 2 : 1,
                    child: ElevatedButton(
                      onPressed: _quantity > 0
                          ? () {
                              widget.onConfirm(_quantity);
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check),
                          const SizedBox(width: 8),
                          Text(_quantity > 0
                              ? 'Tambah ke Keranjang'
                              : 'Pilih Jumlah'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fraction button for quick quantity selection
class _FractionButton extends StatelessWidget {
  final String label;
  final double value;
  final VoidCallback onTap;

  const _FractionButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.primaryColor.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

/// Cart summary bottom sheet
class _CartSummaryBottomSheet extends StatelessWidget {
  final List<TransactionItem> cartItems;
  final double totalAmount;
  final VoidCallback onProcessPayment;

  const _CartSummaryBottomSheet({
    required this.cartItems,
    required this.totalAmount,
    required this.onProcessPayment,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Row(
                children: [
                  const Text(
                    'Ringkasan Keranjang',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Cart items
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(AppTheme.spacingM),
                itemCount: cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingM),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.productName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Text(
                                CurrencyFormatter.format(item.subtotal),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${CurrencyFormatter.format(item.unitPrice)} x ${item.quantity.toInt()} ${item.unit}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Footer with total and button
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Total items
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Item',
                          style: TextStyle(fontSize: 14),
                        ),
                        Text(
                          '${cartItems.length} item',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Total amount
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(totalAmount),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacingM),

                    // Process payment button
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        onProcessPayment();
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: const Text('Proses Pembayaran'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Payment bottom sheet
class _PaymentBottomSheet extends StatefulWidget {
  final double totalAmount;

  const _PaymentBottomSheet({required this.totalAmount});

  @override
  State<_PaymentBottomSheet> createState() => _PaymentBottomSheetState();
}

class _PaymentBottomSheetState extends State<_PaymentBottomSheet> {
  final TextEditingController _controller = TextEditingController();
  double _payment = 0;

  double get _change => _payment - widget.totalAmount;

  // Quick amount suggestions
  List<double> get _quickAmounts {
    final amounts = <double>[];
    final total = widget.totalAmount;

    // Round up to nearest 10000 or 50000
    if (total <= 50000) {
      amounts.add((total / 10000).ceil() * 10000);
      amounts.add(50000);
      amounts.add(100000);
    } else if (total <= 100000) {
      amounts.add((total / 50000).ceil() * 50000);
      amounts.add(100000);
      amounts.add(200000);
    } else {
      amounts.add((total / 100000).ceil() * 100000);
      amounts.add((total / 50000).ceil() * 50000 + 50000);
      amounts.add((total / 100000).ceil() * 100000 + 100000);
    }

    return amounts.toSet().toList()..sort();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setPaymentAmount(double amount) {
    setState(() {
      _payment = amount;
      final amountStr = amount.toInt().toString();
      _controller.text = amountStr.replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Row(
                children: [
                  const Icon(
                    Icons.payment,
                    color: AppTheme.primaryColor,
                    size: 28,
                  ),
                  const SizedBox(width: AppTheme.spacingS),
                  const Text(
                    'Pembayaran',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Content
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppTheme.spacingM),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Total amount card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppTheme.spacingM),
                            decoration: BoxDecoration(
                              color:
                                  AppTheme.primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.primaryColor
                                    .withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'Total Pembayaran',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.format(widget.totalAmount),
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: AppTheme.spacingM),

                          // Payment input section
                          const Text(
                            'Jumlah Bayar',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingS),

                          // Payment input field
                          TextField(
                            controller: _controller,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                            inputFormatters: [
                              CurrencyInputFormatter(),
                            ],
                            decoration: InputDecoration(
                              hintText: '0',
                              hintStyle: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 22,
                              ),
                              prefixText: 'Rp ',
                              prefixStyle: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppTheme.primaryColor,
                                  width: 2,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 2,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppTheme.primaryColor,
                                  width: 2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                // Remove dots (thousands separator) before parsing
                                final cleanValue = value.replaceAll('.', '');
                                _payment = double.tryParse(cleanValue) ?? 0;
                              });
                            },
                            onTap: () {
                              _controller.selection = TextSelection(
                                baseOffset: 0,
                                extentOffset: _controller.text.length,
                              );
                            },
                          ),

                          const SizedBox(height: AppTheme.spacingM),

                          // Quick amount buttons
                          const Text(
                            'Nominal Cepat',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingS),
                          Wrap(
                            spacing: AppTheme.spacingS,
                            runSpacing: AppTheme.spacingS,
                            children: _quickAmounts.map((amount) {
                              return _QuickAmountButton(
                                amount: amount,
                                isSelected: _payment == amount,
                                onTap: () => _setPaymentAmount(amount),
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: AppTheme.spacingM),

                          // Change amount
                          if (_payment > 0)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppTheme.spacingM),
                              decoration: BoxDecoration(
                                color: _change >= 0
                                    ? AppTheme.successColor
                                        .withValues(alpha: 0.1)
                                    : AppTheme.errorColor
                                        .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _change >= 0
                                      ? AppTheme.successColor
                                          .withValues(alpha: 0.3)
                                      : AppTheme.errorColor
                                          .withValues(alpha: 0.3),
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _change >= 0
                                        ? Icons.check_circle_outline
                                        : Icons.error_outline,
                                    color: _change >= 0
                                        ? AppTheme.successColor
                                        : AppTheme.errorColor,
                                    size: 24,
                                  ),
                                  const SizedBox(width: AppTheme.spacingM),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _change >= 0
                                              ? 'Kembalian'
                                              : 'Kurang Bayar',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: _change >= 0
                                                ? AppTheme.successColor
                                                : AppTheme.errorColor,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          CurrencyFormatter.format(
                                              _change.abs()),
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: _change >= 0
                                                ? AppTheme.successColor
                                                : AppTheme.errorColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Footer with action buttons
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacingM),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: Row(
                        children: [
                          // Cancel button
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Batal'),
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingM),

                          // Confirm button
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: _payment >= widget.totalAmount
                                  ? () => Navigator.pop(context, _payment)
                                  : null,
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size.fromHeight(50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_circle),
                                  SizedBox(width: 8),
                                  Text(
                                    'Konfirmasi Bayar',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quick amount button for payment selection
class _QuickAmountButton extends StatelessWidget {
  final double amount;
  final bool isSelected;
  final VoidCallback onTap;

  const _QuickAmountButton({
    required this.amount,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppTheme.primaryColor
          : AppTheme.primaryColor.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
          child: Text(
            CurrencyFormatter.format(amount),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : AppTheme.primaryColor,
            ),
          ),
        ),
      ),
    );
  }
}
