import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/constants.dart';
import 'package:calculator_app/core/providers/theme_provider.dart';
import 'package:calculator_app/core/router.dart';

void main() {
  runApp(const ProviderScope(child: CalculatorApp()));
}

class CalculatorApp extends ConsumerWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      theme: isDarkMode ? AppConstants.darkTheme : AppConstants.lightTheme,
      routerConfig: router,
    );
  }
}
