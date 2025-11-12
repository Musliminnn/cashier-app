import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/product.dart';
import '../data/db/database_helper.dart';

const _uuid = Uuid();

/// Provider for managing products in the inventory
/// Provides CRUD operations for Product model
final productProvider =
    StateNotifierProvider<ProductNotifier, List<Product>>((ref) {
  return ProductNotifier();
});

/// ProductNotifier handles all product-related state management
/// Syncs with Hive database for persistence
class ProductNotifier extends StateNotifier<List<Product>> {
  ProductNotifier() : super([]) {
    loadProducts();
  }

  final _productBox = DatabaseHelper.getProductBox();

  /// Load all products from database
  void loadProducts() {
    state = _productBox.values.toList();
  }

  /// Add a new product to inventory
  Future<void> addProduct({
    required String name,
    required String type,
    required String unit,
    required double stockQuantity,
    required double purchasePrice,
    required double sellingPrice,
  }) async {
    final now = DateTime.now();
    final product = Product(
      id: _uuid.v4(),
      name: name,
      type: type,
      unit: unit,
      stockQuantity: stockQuantity,
      purchasePrice: purchasePrice,
      sellingPrice: sellingPrice,
      createdAt: now,
      updatedAt: now,
    );

    await _productBox.put(product.id, product);
    loadProducts();
  }

  /// Update existing product
  Future<void> updateProduct(Product product) async {
    final updatedProduct = product.copyWith(updatedAt: DateTime.now());
    await _productBox.put(updatedProduct.id, updatedProduct);
    loadProducts();
  }

  /// Delete product from inventory
  Future<void> deleteProduct(String productId) async {
    await _productBox.delete(productId);
    loadProducts();
  }

  /// Reduce stock quantity after sale
  Future<void> reduceStock(String productId, double quantity) async {
    final product = _productBox.get(productId);
    if (product != null) {
      final updatedProduct = product.copyWith(
        stockQuantity: product.stockQuantity - quantity,
        updatedAt: DateTime.now(),
      );
      await _productBox.put(productId, updatedProduct);
      loadProducts();
    }
  }

  /// Add stock quantity (for restocking)
  Future<void> addStock(String productId, double quantity) async {
    final product = _productBox.get(productId);
    if (product != null) {
      final updatedProduct = product.copyWith(
        stockQuantity: product.stockQuantity + quantity,
        updatedAt: DateTime.now(),
      );
      await _productBox.put(productId, updatedProduct);
      loadProducts();
    }
  }

  /// Get product by ID
  Product? getProductById(String productId) {
    return _productBox.get(productId);
  }

  /// Get products with low stock (less than 10 units)
  List<Product> getLowStockProducts() {
    return state.where((product) => product.isLowStock).toList();
  }

  /// Search products by name
  List<Product> searchProducts(String query) {
    if (query.isEmpty) return state;
    return state
        .where((product) =>
            product.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}
