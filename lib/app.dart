import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:thriftstore_app/core/constants/app_constants.dart';
import 'package:thriftstore_app/core/theme/app_theme.dart';
import 'package:thriftstore_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:thriftstore_app/features/auth/presentation/screens/login_screen.dart';
import 'package:thriftstore_app/features/catalog/presentation/providers/catalog_provider.dart';
import 'package:thriftstore_app/features/catalog/presentation/screens/catalog_screen.dart';

class ThriftStoreApp extends StatelessWidget {
  const ThriftStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider<CatalogProvider>(
          create: (_) => CatalogProvider(),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 12),
              Text('Memuat ThriftStore...'),
            ],
          ),
        ),
      );
    }

    if (auth.isAuthenticated) {
      return const CatalogScreen();
    }

    return const LoginScreen();
  }
}
