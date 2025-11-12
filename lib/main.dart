import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'data/db/database_helper.dart';
import 'data/db/data_seeder.dart';
import 'ui/pages/login_page.dart';

/// Main entry point of the application
/// Initializes database and runs the app
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive database
  await DatabaseHelper.initDatabase();

  // Seed sample data (only runs if database is empty)
  await DataSeeder.seedAll();

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

/// Root widget of the application
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const LoginPage(),
    );
  }
}
