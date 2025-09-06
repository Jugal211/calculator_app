import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class GSTCalculator extends CalculatorScreen {
  const GSTCalculator({super.key}) : super(title: 'GST Calculator');

  @override
  State<CalculatorScreen> createState() => _GSTCalculatorState();
}

class _GSTCalculatorState extends CalculatorScreenState<GSTCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _gstRateController = TextEditingController();
  final _cessRateController = TextEditingController();

  bool _isGSTInclusive = false;
  bool _includeCess = false;

  final Map<String, double> _standardRates = {
    'Nil Rate': 0,
    'Essential Items': 5,
    'Standard Rate': 12,
    'Standard Rate Plus': 18,
    'Luxury Rate': 28,
  };

  List<CalculatorResult>? _results;

  @override
  void dispose() {
    _amountController.dispose();
    _gstRateController.dispose();
    _cessRateController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Amount Type',
      controller: TextEditingController(),
      trailing: Switch(
        value: _isGSTInclusive,
        onChanged: (value) => setState(() => _isGSTInclusive = value),
      ),
      enabled: false,
      helperText: 'Toggle between inclusive/exclusive',
    ),
    CalculatorFormField(
      label: _isGSTInclusive
          ? 'Amount (Including GST)'
          : 'Amount (Excluding GST)',
      prefix: '₹',
      controller: _amountController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter amount';
        }
        return null;
      },
      autofocus: true,
      helperText: _isGSTInclusive
          ? 'Amount including GST'
          : 'Net amount before GST',
    ),
    CalculatorFormField(
      label: 'GST Rate',
      suffixWidget: Text('%'),
      controller: _gstRateController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter GST rate';
        }
        return null;
      },
      helperText: 'Standard rates: 0%, 5%, 12%, 18%, 28%',
    ),
    CalculatorFormField(
      label: 'Include Cess',
      controller: TextEditingController(),
      trailing: Switch(
        value: _includeCess,
        onChanged: (value) => setState(() => _includeCess = value),
      ),
      enabled: false,
      helperText: 'Add compensation cess',
    ),
    if (_includeCess)
      CalculatorFormField(
        label: 'Cess Rate',
        suffixWidget: Text('%'),
        controller: _cessRateController,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter cess rate';
          }
          return null;
        },
        helperText: 'Compensation cess rate',
      ),
  ];

  @override
  void calculate() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text);
    final gstRate = double.parse(_gstRateController.text) / 100;
    final cessRate = _includeCess && _cessRateController.text.isNotEmpty
        ? double.parse(_cessRateController.text) / 100
        : 0.0;

    double baseAmount;
    double gstAmount;
    double cessAmount;
    double totalAmount;

    if (_isGSTInclusive) {
      // Calculate base amount from inclusive amount
      baseAmount = amount / (1 + gstRate + cessRate);
      gstAmount = baseAmount * gstRate;
      cessAmount = baseAmount * cessRate;
      totalAmount = amount;
    } else {
      // Calculate GST from exclusive amount
      baseAmount = amount;
      gstAmount = baseAmount * gstRate;
      cessAmount = baseAmount * cessRate;
      totalAmount = baseAmount + gstAmount + cessAmount;
    }

    // Calculate CGST and SGST (assuming equal split)
    final cgst = gstAmount / 2;
    final sgst = gstAmount / 2;

    // Find the closest standard rate
    String? applicableRate;
    double minDiff = double.infinity;
    for (var entry in _standardRates.entries) {
      final diff = (entry.value - (gstRate * 100)).abs();
      if (diff < minDiff) {
        minDiff = diff;
        applicableRate = entry.key;
      }
    }

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Base Amount',
          value: baseAmount,
          highlight: true,
          description: 'Amount before taxes',
        ),
        CalculatorResult(
          label: 'CGST',
          value: cgst,
          description: 'Central GST (${(gstRate * 50).toStringAsFixed(1)}%)',
        ),
        CalculatorResult(
          label: 'SGST',
          value: sgst,
          description: 'State GST (${(gstRate * 50).toStringAsFixed(1)}%)',
        ),
        if (_includeCess && cessAmount > 0)
          CalculatorResult(
            label: 'Cess Amount',
            value: cessAmount,
            description: 'Compensation Cess',
          ),
        CalculatorResult(
          label: 'Total Tax',
          value: gstAmount + cessAmount,
          description: 'Total GST + Cess',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Final Amount',
          value: totalAmount,
          highlight: true,
          description: 'Total including all taxes',
        ),
        CalculatorResult(label: 'Tax Analysis', value: 0, isSection: true),
        CalculatorResult(
          label: 'Tax Rate Category',
          value: 0,
          description: applicableRate ?? 'Custom Rate',
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Effective Tax Rate',
          value: ((totalAmount / baseAmount - 1) * 100),
          description: 'Total tax burden',
          isPercentage: true,
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Tax Ratio',
          value: ((gstAmount + cessAmount) / baseAmount * 100),
          description: 'Tax as % of base amount',
          isPercentage: true,
          isCurrency: false,
        ),
      ];
    });
  }

  @override
  Widget buildResults() {
    if (_results == null) {
      return const SizedBox.shrink();
    }

    return CalculatorResultsCard(results: _results!);
  }
}
