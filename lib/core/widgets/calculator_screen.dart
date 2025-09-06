import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/comparison_provider.dart';
import 'comparison_results_sheet.dart';

class CalculatorFormField {
  final String label;
  final String? prefix;
  final String? suffix;
  final Widget? suffixWidget;
  final Widget? trailing;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType keyboardType;
  final String? helperText;
  final bool autofocus;
  final bool enabled;

  CalculatorFormField({
    required this.label,
    this.prefix,
    this.suffix,
    this.suffixWidget,
    this.trailing,
    required this.controller,
    this.validator,
    this.inputFormatters,
    this.keyboardType = TextInputType.number,
    this.helperText,
    this.autofocus = false,
    this.enabled = true,
  });
}

abstract class CalculatorScreen extends ConsumerStatefulWidget {
  final String title;

  const CalculatorScreen({super.key, required this.title});

  @override
  ConsumerState<CalculatorScreen> createState();
}

abstract class CalculatorScreenState<T extends CalculatorScreen>
    extends ConsumerState<T> {
  final _formKey = GlobalKey<FormState>();
  List<CalculatorFormField> get fields;

  void calculate();
  Widget buildResults();

  @override
  void dispose() {
    for (var field in fields) {
      field.controller.dispose();
    }
    super.dispose();
  }

  void _resetForm() {
    for (var field in fields) {
      field.controller.clear();
    }
    setState(() {});
  }

  void _saveComparison() {
    if (!_formKey.currentState!.validate()) return;
    calculate();

    final notifier = ref.read(comparisonProvider.notifier);

    // Save current input values and results
    final result = {
      'timestamp': DateTime.now().toIso8601String(),
      'inputs': {for (var field in fields) field.label: field.controller.text},
      'results': getComparisonResults(),
    };

    notifier.saveResult(widget.runtimeType.toString(), result);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Results saved for comparison')),
    );
  }

  Map<String, dynamic> getComparisonResults() {
    // Override this in calculator implementations to provide
    // results for comparison
    return {};
  }

  void _showComparisonResults() {
    final results = ref
        .read(comparisonProvider.notifier)
        .getResults(widget.runtimeType.toString());

    showModalBottomSheet(
      context: context,
      builder: (context) => ComparisonResultsSheet(results: results),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.restore),
            onPressed: _resetForm,
            tooltip: 'Reset form',
          ),
          IconButton(
            icon: const Icon(Icons.compare_arrows),
            onPressed: _saveComparison,
            tooltip: 'Save for comparison',
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed:
                ref
                    .read(comparisonProvider.notifier)
                    .hasResults(widget.runtimeType.toString())
                ? _showComparisonResults
                : null,
            tooltip: 'View saved comparisons',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...fields.map(
                (field) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: field.controller,
                          decoration: InputDecoration(
                            labelText: field.label,
                            prefixText: field.prefix,
                            suffixText: field.suffix,
                            suffixIcon: field.suffixWidget,
                            helperText: field.helperText,
                            border: const OutlineInputBorder(),
                          ),
                          keyboardType: field.keyboardType,
                          inputFormatters: field.inputFormatters,
                          validator: field.validator,
                          autofocus: field.autofocus,
                          enabled: field.enabled,
                        ),
                      ),
                      if (field.trailing != null) ...[
                        const SizedBox(width: 8),
                        field.trailing!,
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    calculate();
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
                child: const Text('Calculate'),
              ),
              const SizedBox(height: 24),
              buildResults(),
            ],
          ),
        ),
      ),
    );
  }
}
