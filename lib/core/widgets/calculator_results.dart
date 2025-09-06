import 'package:flutter/material.dart';
import 'package:calculator_app/core/currency_formatter.dart';

class CalculatorResult {
  final String label;
  final double value;
  final bool highlight;
  final String? description;
  final bool isCurrency;
  final bool isPercentage;
  final bool isSection;

  const CalculatorResult({
    required this.label,
    required this.value,
    this.highlight = false,
    this.description,
    this.isCurrency = true,
    this.isPercentage = false,
    this.isSection = false,
  });

  String get formattedValue {
    if (isCurrency) {
      return CurrencyFormatter.format(value);
    } else if (isPercentage) {
      return '${value.toStringAsFixed(2)}%';
    }
    return value.toStringAsFixed(2);
  }
}

class CalculatorResultsCard extends StatelessWidget {
  final List<CalculatorResult> results;

  const CalculatorResultsCard({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < results.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              ResultRow(result: results[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class ResultRow extends StatelessWidget {
  final CalculatorResult result;

  const ResultRow({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(result.label, style: theme.textTheme.titleMedium),
            Text(
              result.formattedValue,
              style: theme.textTheme.titleMedium?.copyWith(
                color: result.highlight ? theme.colorScheme.primary : null,
                fontWeight: result.highlight ? FontWeight.bold : null,
              ),
            ),
          ],
        ),
        if (result.description != null) ...[
          const SizedBox(height: 4),
          Text(
            result.description!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
            ),
          ),
        ],
      ],
    );
  }
}
