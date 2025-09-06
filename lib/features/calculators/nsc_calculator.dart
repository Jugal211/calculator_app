import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class NSCCalculator extends CalculatorScreen {
  const NSCCalculator({super.key}) : super(title: 'NSC Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _NSCCalculatorState();
}

class _NSCCalculatorState extends CalculatorScreenState<NSCCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _investmentAmountController = TextEditingController();
  final _taxBracketController = TextEditingController(text: '30');
  final _expectedInflationController = TextEditingController(text: '6');

  bool _isMultipleNSCs = false;
  bool _showRealReturns = false;
  bool _showTaxBenefits = false;
  String _investmentMode = 'Single'; // Single or Multiple

  // Current NSC rate (update as per latest rates)
  final double _interestRate = 7.7;

  // NSC matures after 5 years
  final int _tenureYears = 5;

  List<CalculatorResult>? _results;

  @override
  void dispose() {
    _investmentAmountController.dispose();
    _taxBracketController.dispose();
    _expectedInflationController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Investment Amount',
      prefix: '₹',
      controller: _investmentAmountController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter investment amount';
        }
        final amount = int.tryParse(value) ?? 0;
        if (amount < 1000) {
          return 'Minimum investment is ₹1,000';
        }
        if (amount % 100 != 0) {
          return 'Amount should be in multiples of ₹100';
        }
        if (amount > 500000) {
          return 'Consider splitting large investments';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Amount to invest (Min: ₹1,000)',
    ),
    CalculatorFormField(
      label: 'Investment Mode',
      controller: TextEditingController(),
      suffixWidget: DropdownButton<String>(
        value: _investmentMode,
        items: ['Single', 'Multiple']
            .map((mode) => DropdownMenuItem(value: mode, child: Text(mode)))
            .toList(),
        onChanged: (value) => setState(() {
          _investmentMode = value!;
          _isMultipleNSCs = value == 'Multiple';
        }),
      ),
      enabled: false,
      helperText: 'Single or multiple certificates',
    ),
    CalculatorFormField(
      label: 'Show Tax Benefits',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showTaxBenefits,
        onChanged: (value) => setState(() => _showTaxBenefits = value),
      ),
      enabled: false,
      helperText: 'Calculate Section 80C benefits',
    ),
    if (_showTaxBenefits)
      CalculatorFormField(
        label: 'Tax Bracket',
        suffix: '%',
        controller: _taxBracketController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter tax bracket';
          }
          final rate = int.tryParse(value) ?? 0;
          if (rate <= 0 || rate > 42) {
            return 'Enter valid tax rate (1-42%)';
          }
          return null;
        },
        helperText: 'Your income tax slab rate',
      ),
    CalculatorFormField(
      label: 'Show Real Returns',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showRealReturns,
        onChanged: (value) => setState(() => _showRealReturns = value),
      ),
      enabled: false,
      helperText: 'Account for inflation',
    ),
    if (_showRealReturns)
      CalculatorFormField(
        label: 'Expected Inflation',
        suffix: '%',
        controller: _expectedInflationController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        helperText: 'Annual inflation rate',
      ),
  ];

  @override
  void calculate() {
    if (!_formKey.currentState!.validate()) return;

    // Parse input values
    final investment = double.parse(_investmentAmountController.text);
    final inflation = _showRealReturns
        ? double.tryParse(_expectedInflationController.text) ?? 6.0
        : 0.0;
    final taxBracket = _showTaxBenefits
        ? double.tryParse(_taxBracketController.text) ?? 30.0
        : 0.0;

    // Calculate compounded returns
    double maturityAmount = investment;
    List<Map<String, double>> yearlyBreakdown = [];
    double yearlyInterestForTax = 0;

    // Calculate year by year compounding
    for (int year = 1; year <= _tenureYears; year++) {
      double interest = maturityAmount * (_interestRate / 100);
      yearlyInterestForTax = interest;
      maturityAmount += interest;

      yearlyBreakdown.add({
        'year': year.toDouble(),
        'balance': maturityAmount,
        'interest': interest,
      });
    }

    final totalInterest = maturityAmount - investment;
    final realReturn = _interestRate - inflation;

    // Calculate tax benefits
    double taxSaving = 0;
    double effectiveReturn = 0;
    double netReturn = 0;

    if (_showTaxBenefits) {
      taxSaving = investment * (taxBracket / 100);
      final effectiveCost = investment - taxSaving;
      effectiveReturn = _calculateEffectiveReturn(
        investment: investment,
        maturityAmount: maturityAmount,
        taxSaving: taxSaving,
        years: _tenureYears,
      );
      final taxOnInterest = yearlyInterestForTax * (taxBracket / 100);
      netReturn = effectiveReturn - (taxOnInterest / investment * 100);
    }

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Investment Summary',
          value: 0,
          isSection: true,
        ),
        CalculatorResult(
          label: 'Interest Rate',
          value: _interestRate,
          description: 'Current NSC rate',
          isPercentage: true,
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Maturity Amount',
          value: maturityAmount,
          description: 'Amount after $_tenureYears years',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Total Interest',
          value: totalInterest,
          description: 'Interest earned over $_tenureYears years',
          highlight: true,
        ),
        if (_showRealReturns) ...[
          CalculatorResult(
            label: 'Real Return',
            value: realReturn,
            description: 'Return adjusted for inflation',
            isPercentage: true,
            isCurrency: false,
            highlight: realReturn > 0,
          ),
          CalculatorResult(
            label: 'Real Value at Maturity',
            value: _calculateRealValue(maturityAmount, inflation, _tenureYears),
            description: 'Maturity value after inflation',
          ),
        ],
        if (_showTaxBenefits) ...[
          CalculatorResult(label: 'Tax Benefits', value: 0, isSection: true),
          CalculatorResult(
            label: 'Section 80C Benefit',
            value: taxSaving,
            description: 'Tax saved under Section 80C',
            highlight: true,
          ),
          CalculatorResult(
            label: 'Effective Return',
            value: effectiveReturn,
            description: 'Return considering tax benefit',
            isPercentage: true,
            isCurrency: false,
            highlight: true,
          ),
          CalculatorResult(
            label: 'Post-tax Return',
            value: netReturn,
            description: 'Return after tax on interest',
            isPercentage: true,
            isCurrency: false,
          ),
        ],
        CalculatorResult(
          label: 'Year-wise Breakdown',
          value: 0,
          isSection: true,
        ),
        ...yearlyBreakdown.map(
          (year) => CalculatorResult(
            label: 'Year ${year['year']?.toInt()}',
            value: year['interest'] ?? 0,
            description:
                'Balance: ₹${(year['balance'] ?? 0).toStringAsFixed(2)}',
          ),
        ),
        if (_isMultipleNSCs)
          CalculatorResult(
            label: 'Investment Strategy',
            value: 0,
            isSection: true,
          ),
        if (_isMultipleNSCs)
          CalculatorResult(
            label: 'Suggested Split',
            value: investment / 2,
            description: 'Ladder investment over 2 certificates',
            highlight: true,
          ),
      ];
    });
  }

  double _calculateEffectiveReturn({
    required double investment,
    required double maturityAmount,
    required double taxSaving,
    required int years,
  }) {
    final effectiveCost = investment - taxSaving;
    return (pow(maturityAmount / effectiveCost, 1 / years) - 1) * 100;
  }

  double _calculateRealValue(double futureValue, double inflation, int years) {
    return futureValue / pow(1 + (inflation / 100), years);
  }

  @override
  Widget buildResults() {
    if (_results == null) {
      return const SizedBox.shrink();
    }

    return CalculatorResultsCard(results: _results!);
  }
}
