import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/category_provider.dart';
import 'providers/transaction_provider.dart';
import 'ui/screens/main_screen.dart';

/// Konfigurasi MaterialApp TrackerF
class TrackerFApp extends StatelessWidget {
  const TrackerFApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CategoryProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => TransactionProvider()..loadData(),
        ),
      ],
      child: MaterialApp(
        title: 'TrackerF',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const MainScreen(),
      ),
    );
  }
}
