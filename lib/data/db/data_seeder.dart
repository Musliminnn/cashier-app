import 'package:uuid/uuid.dart';
import '../models/product.dart';
import '../models/transaction.dart';
import '../models/transaction_item.dart';
import '../models/user.dart';
import 'database_helper.dart';

/// DataSeeder class for populating database with sample data
/// Useful for testing and demonstration purposes
class DataSeeder {
  static const _uuid = Uuid();

  /// Seed sample products into database
  static Future<void> seedProducts() async {
    final productBox = DatabaseHelper.getProductBox();

    // Check if products already exist
    if (productBox.isNotEmpty) {
      print('Products already seeded');
      return;
    }

    final now = DateTime.now();

    // Sample fresh fruits
    final products = [
      Product(
        id: _uuid.v4(),
        name: 'Apel Malang',
        type: 'Fresh/Wet',
        unit: 'kg',
        stockQuantity: 50,
        purchasePrice: 15000,
        sellingPrice: 20000,
        createdAt: now,
        updatedAt: now,
      ),
      Product(
        id: _uuid.v4(),
        name: 'Jeruk Pontianak',
        type: 'Fresh/Wet',
        unit: 'kg',
        stockQuantity: 40,
        purchasePrice: 12000,
        sellingPrice: 18000,
        createdAt: now,
        updatedAt: now,
      ),
      Product(
        id: _uuid.v4(),
        name: 'Pisang Cavendish',
        type: 'Fresh/Wet',
        unit: 'bundle',
        stockQuantity: 30,
        purchasePrice: 20000,
        sellingPrice: 25000,
        createdAt: now,
        updatedAt: now,
      ),
      Product(
        id: _uuid.v4(),
        name: 'Mangga Harum Manis',
        type: 'Fresh/Wet',
        unit: 'kg',
        stockQuantity: 25,
        purchasePrice: 18000,
        sellingPrice: 25000,
        createdAt: now,
        updatedAt: now,
      ),
      Product(
        id: _uuid.v4(),
        name: 'Semangka',
        type: 'Fresh/Wet',
        unit: 'kg',
        stockQuantity: 60,
        purchasePrice: 8000,
        sellingPrice: 12000,
        createdAt: now,
        updatedAt: now,
      ),
      // Sample vegetables
      Product(
        id: _uuid.v4(),
        name: 'Tomat',
        type: 'Fresh/Wet',
        unit: 'kg',
        stockQuantity: 35,
        purchasePrice: 10000,
        sellingPrice: 15000,
        createdAt: now,
        updatedAt: now,
      ),
      Product(
        id: _uuid.v4(),
        name: 'Wortel',
        type: 'Fresh/Wet',
        unit: 'kg',
        stockQuantity: 40,
        purchasePrice: 8000,
        sellingPrice: 12000,
        createdAt: now,
        updatedAt: now,
      ),
      Product(
        id: _uuid.v4(),
        name: 'Bayam',
        type: 'Fresh/Wet',
        unit: 'bundle',
        stockQuantity: 20,
        purchasePrice: 3000,
        sellingPrice: 5000,
        createdAt: now,
        updatedAt: now,
      ),
      Product(
        id: _uuid.v4(),
        name: 'Kentang',
        type: 'Dry',
        unit: 'kg',
        stockQuantity: 50,
        purchasePrice: 12000,
        sellingPrice: 16000,
        createdAt: now,
        updatedAt: now,
      ),
      Product(
        id: _uuid.v4(),
        name: 'Bawang Merah',
        type: 'Dry',
        unit: 'kg',
        stockQuantity: 30,
        purchasePrice: 35000,
        sellingPrice: 45000,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    // Add products to database
    for (final product in products) {
      await productBox.put(product.id, product);
    }

    print('${products.length} products seeded successfully');
  }

  /// Seed sample transactions for demonstration
  static Future<void> seedTransactions() async {
    final transactionBox = DatabaseHelper.getTransactionBox();
    final transactionItemBox = DatabaseHelper.getTransactionItemBox();
    final productBox = DatabaseHelper.getProductBox();

    // Check if transactions already exist
    if (transactionBox.isNotEmpty) {
      print('Transactions already seeded');
      return;
    }

    final now = DateTime.now();
    final products = productBox.values.toList();

    // Create sample transaction 1
    final transaction1Id = _uuid.v4();
    final transaction1 = Transaction(
      id: transaction1Id,
      receiptNumber: 'INV-${now.year}${now.month}${now.day}-001',
      transactionDate: now.subtract(const Duration(hours: 2)),
      totalAmount: 60000,
      totalItems: 2,
      paymentAmount: 100000,
      changeAmount: 40000,
      notes: 'Pelanggan langganan',
      createdAt: now.subtract(const Duration(hours: 2)),
    );

    // Transaction items for transaction 1
    final item1 = TransactionItem(
      id: _uuid.v4(),
      transactionId: transaction1Id,
      productId: products[0].id, // Apel Malang
      productName: products[0].name,
      unit: products[0].unit,
      quantity: 2,
      unitPrice: products[0].sellingPrice,
      subtotal: 40000,
      purchasePrice: products[0].purchasePrice,
      createdAt: now.subtract(const Duration(hours: 2)),
    );

    final item2 = TransactionItem(
      id: _uuid.v4(),
      transactionId: transaction1Id,
      productId: products[5].id, // Tomat
      productName: products[5].name,
      unit: products[5].unit,
      quantity: 1.5,
      unitPrice: products[5].sellingPrice,
      subtotal: 22500,
      purchasePrice: products[5].purchasePrice,
      createdAt: now.subtract(const Duration(hours: 2)),
    );

    // Save transaction 1
    await transactionBox.put(transaction1.id, transaction1);
    await transactionItemBox.put(item1.id, item1);
    await transactionItemBox.put(item2.id, item2);

    // Update stock
    products[0].stockQuantity -= 2;
    products[0].updatedAt = now;
    await productBox.put(products[0].id, products[0]);

    products[5].stockQuantity -= 1.5;
    products[5].updatedAt = now;
    await productBox.put(products[5].id, products[5]);

    print('Sample transactions seeded successfully');
  }

  /// Seed default users (superadmin and kasir)
  static Future<void> seedUsers() async {
    final userBox = DatabaseHelper.getUserBox();

    // Check if users already exist
    if (userBox.isNotEmpty) {
      print('Users already seeded');
      return;
    }

    final users = [
      User(
        id: _uuid.v4(),
        username: 'admin',
        password: 'admin123',
        role: 'superadmin',
        name: 'Super Admin',
      ),
      User(
        id: _uuid.v4(),
        username: 'kasir',
        password: 'kasir123',
        role: 'kasir',
        name: 'Kasir',
      ),
    ];

    // Add users to database
    for (final user in users) {
      await userBox.put(user.id, user);
    }

    print('${users.length} users seeded successfully');
  }

  /// Seed all data (products, transactions, and users)
  static Future<void> seedAll() async {
    await seedUsers();
    await seedProducts();
    await seedTransactions();
    print('All data seeded successfully!');
  }
}
