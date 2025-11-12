/// App-wide constants for the POS application
class AppConstants {
  // Database constants
  static const String productBoxName = 'products';
  static const String transactionBoxName = 'transactions';
  static const String transactionItemBoxName = 'transaction_items';
  static const String userBoxName = 'users';

  // App metadata
  static const String appName = 'POS Buah & Sayur';
  static const String appVersion = '1.0.0';

  // Product types
  static const String productTypeFresh = 'Basah';
  static const String productTypeDry = 'Kering';

  // Units
  static const List<String> availableUnits = [
    'kg',
    'pcs',
    'bundle',
    'pack',
    'gram',
  ];

  // Receipt settings
  static const String receiptPrefix = 'INV';

  // Date formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String timeFormat = 'HH:mm';
}
