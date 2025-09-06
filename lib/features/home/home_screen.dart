import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:calculator_app/core/constants.dart';
import 'package:calculator_app/core/models/calculator.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _getCategoryTitle(CalculatorCategory category) {
    switch (category) {
      case CalculatorCategory.investment:
        return 'Investment Calculators';
      case CalculatorCategory.tax:
        return 'Tax Calculators';
      case CalculatorCategory.loan:
        return 'Loan & EMI Calculators';
      case CalculatorCategory.salary:
        return 'Salary Calculators';
      case CalculatorCategory.retirement:
        return 'Retirement Planning';
      case CalculatorCategory.insurance:
        return 'Insurance Calculators';
      case CalculatorCategory.savings:
        return 'Savings Calculators';
      case CalculatorCategory.education:
        return 'Education Planning';
      case CalculatorCategory.financial:
        return 'Financial Tools';
      case CalculatorCategory.misc:
        return 'Other Calculators';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Group calculators by category
    final groupedCalculators = <CalculatorCategory, List<Calculator>>{};
    for (final calculator in calculators) {
      groupedCalculators.putIfAbsent(calculator.category, () => []);
      groupedCalculators[calculator.category]!.add(calculator);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: groupedCalculators.length,
        itemBuilder: (context, index) {
          final category = groupedCalculators.keys.elementAt(index);
          final categoryCalculators = groupedCalculators[category]!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  _getCategoryTitle(category),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.2,
                ),
                itemCount: categoryCalculators.length,
                itemBuilder: (context, index) {
                  final calculator = categoryCalculators[index];
                  return CalculatorCard(
                    icon: calculator.icon,
                    title: calculator.title,
                    onTap: () => context.go(calculator.route),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}

class CalculatorCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const CalculatorCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
