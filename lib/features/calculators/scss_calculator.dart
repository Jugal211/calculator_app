import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class SCSSCalculator extends CalculatorScreen {
  const SCSSCalculator({super.key}) : super(title: 'SCSS Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _SCSSCalculatorState();
}

class _SCSSCalculatorState extends CalculatorScreenState<SCSSCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _investmentAmountController = TextEditingController();
  final _ageController = TextEditingController();
  final _expectedInflationController = TextEditingController(text: '6');

  bool _isJointAccount = false;
  bool _isExtendingTenure = false;
  bool _showRealReturns = false;
  String _interestFrequency = 'Quarterly';

  // Current SCSS rate (update as per latest rates)
  final double _interestRate = 8.2;

  final List<String> _payoutFrequencies = [
    'Quarterly',
    'Monthly', // Through post-maturity interest scheme
  ];

  List<CalculatorResult>? _results;

  @override
  void dispose() {
    _investmentAmountController.dispose();
    _ageController.dispose();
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
        if (amount > 1500000) {
          return 'Maximum investment is ₹15,00,000';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Amount to invest (₹1,000 - ₹15,00,000)',
    ),
    CalculatorFormField(
      label: 'Age',
      suffix: 'years',
      controller: _ageController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your age';
        }
        final age = int.tryParse(value) ?? 0;
        if (age < 60) {
          return 'Minimum age is 60 years';
        }
        if (age > 100) {
          return 'Please enter a valid age';
        }
        return null;
      },
      helperText: 'Minimum age: 60 years',
    ),
    CalculatorFormField(
      label: 'Interest Frequency',
      controller: TextEditingController(),
      suffixWidget: DropdownButton<String>(
        value: _interestFrequency,
        items: _payoutFrequencies
            .map((freq) => DropdownMenuItem(value: freq, child: Text(freq)))
            .toList(),
        onChanged: (value) => setState(() => _interestFrequency = value!),
      ),
      enabled: false,
      helperText: 'Interest payout frequency',
    ),
    CalculatorFormField(
      label: 'Joint Account',
      controller: TextEditingController(),
      trailing: Switch(
        value: _isJointAccount,
        onChanged: (value) => setState(() => _isJointAccount = value),
      ),
      enabled: false,
      helperText: 'Open joint account with eligible spouse',
    ),
    CalculatorFormField(
      label: 'Extend Tenure',
      controller: TextEditingController(),
      trailing: Switch(
        value: _isExtendingTenure,
        onChanged: (value) => setState(() => _isExtendingTenure = value),
      ),
      enabled: false,
      helperText: 'Extend for additional 3 years after maturity',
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

    // Calculate interest based on frequency
    double yearlyInterest = investment * (_interestRate / 100);
    double frequencyMultiplier;
    String frequencyDescription;
    int paymentsPerYear;

    switch (_interestFrequency) {
      case 'Monthly':
        frequencyMultiplier = 1 / 12;
        frequencyDescription = 'Monthly payout';
        paymentsPerYear = 12;
        break;
      case 'Quarterly':
        frequencyMultiplier = 1 / 4;
        frequencyDescription = 'Quarterly payout';
        paymentsPerYear = 4;
        break;
      default:
        frequencyMultiplier = 1 / 4;
        frequencyDescription = 'Quarterly payout';
        paymentsPerYear = 4;
    }

    final periodicPayout = yearlyInterest * frequencyMultiplier;
    final effectiveRate = _calculateEffectiveRate(
      _interestRate,
      paymentsPerYear,
    );
    final realReturn = _interestRate - inflation;

    // Calculate extended tenure benefits if applicable
    double extendedTenureInterest = 0;
    if (_isExtendingTenure) {
      extendedTenureInterest = yearlyInterest * 3; // Additional 3 years
    }

    // Tax calculation (considering basic tax exemption)
    double yearlyTax = 0;
    String taxDescription = 'No tax applicable';

    if (yearlyInterest > 50000) {
      yearlyTax = (yearlyInterest - 50000) * 0.1; // 10% TDS above ₹50,000
      taxDescription = '10% TDS on interest above ₹50,000';
    }

    // Maturity calculation
    final maturityPeriod = _isExtendingTenure ? 8 : 5; // Years
    final totalInterest = yearlyInterest * maturityPeriod;
    final maturityAmount = investment + (yearlyInterest * maturityPeriod);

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
          description: 'Current SCSS rate',
          isPercentage: true,
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Periodic Payout',
          value: periodicPayout,
          description: frequencyDescription,
          highlight: true,
        ),
        CalculatorResult(
          label: 'Yearly Interest',
          value: yearlyInterest,
          description: 'Total annual interest',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Effective Return',
          value: effectiveRate,
          description: 'Including compounding effect',
          isPercentage: true,
          isCurrency: false,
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
            label: 'Real Value After Maturity',
            value: _calculateRealValue(
              maturityAmount,
              inflation,
              maturityPeriod,
            ),
            description: 'Maturity value after inflation',
          ),
        ],
        CalculatorResult(label: 'Tax Implications', value: 0, isSection: true),
        CalculatorResult(
          label: 'TDS Amount',
          value: yearlyTax,
          description: taxDescription,
        ),
        CalculatorResult(
          label: 'Net Annual Interest',
          value: yearlyInterest - yearlyTax,
          description: 'Interest after TDS',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Net Periodic Payout',
          value: (yearlyInterest - yearlyTax) * frequencyMultiplier,
          description: 'Net $frequencyDescription',
          highlight: true,
        ),
        CalculatorResult(label: 'Maturity Analysis', value: 0, isSection: true),
        CalculatorResult(
          label: 'Total Interest',
          value: totalInterest,
          description: 'Interest over ${maturityPeriod} years',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Maturity Amount',
          value: maturityAmount,
          description: 'Principal + Total Interest',
          highlight: true,
        ),
        if (_isExtendingTenure)
          CalculatorResult(
            label: 'Extended Tenure Benefits',
            value: extendedTenureInterest,
            description: 'Additional interest for 3 years',
            highlight: true,
          ),
        CalculatorResult(
          label: 'Investment Analysis',
          value: 0,
          isSection: true,
        ),
        CalculatorResult(
          label: 'Interest to Investment',
          value: (yearlyInterest / investment) * 100,
          description: 'Annual return ratio',
          isPercentage: true,
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Return on Investment',
          value: (totalInterest / investment) * 100,
          description: 'Total return ratio',
          isPercentage: true,
          isCurrency: false,
          highlight: true,
        ),
      ];
    });
  }

  double _calculateEffectiveRate(double nominalRate, int paymentsPerYear) {
    return (pow(1 + (nominalRate / (100 * paymentsPerYear)), paymentsPerYear) -
            1) *
        100;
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
