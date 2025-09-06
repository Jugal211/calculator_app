import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class PostOfficeMISCalculator extends CalculatorScreen {
  const PostOfficeMISCalculator({super.key})
    : super(title: 'Post Office MIS Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() =>
      _PostOfficeMISCalculatorState();
}

class _PostOfficeMISCalculatorState
    extends CalculatorScreenState<PostOfficeMISCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _investmentAmountController = TextEditingController();
  final _jointHolderIncomeController = TextEditingController();
  final _expectedInflationController = TextEditingController(text: '6');

  bool _isJointAccount = false;
  bool _showRealReturns = false;
  String _interestFrequency = 'Monthly';

  // Current Post Office MIS rate (update as per latest rates)
  final double _interestRate = 7.1;

  final List<String> _payoutFrequencies = [
    'Monthly',
    'Quarterly',
    'Half-yearly',
    'Annually',
  ];

  List<CalculatorResult>? _results;

  @override
  void dispose() {
    _investmentAmountController.dispose();
    _jointHolderIncomeController.dispose();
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
        if (amount > 900000) {
          return 'Maximum investment is ₹9,00,000';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Amount to invest (₹1,000 - ₹9,00,000)',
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
      helperText: 'Open joint account',
    ),
    if (_isJointAccount)
      CalculatorFormField(
        label: 'Joint Holder Income',
        prefix: '₹',
        controller: _jointHolderIncomeController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        helperText: 'Annual income of joint holder',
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

    // Calculate payouts based on frequency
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
      case 'Half-yearly':
        frequencyMultiplier = 1 / 2;
        frequencyDescription = 'Half-yearly payout';
        paymentsPerYear = 2;
        break;
      case 'Annually':
        frequencyMultiplier = 1;
        frequencyDescription = 'Annual payout';
        paymentsPerYear = 1;
        break;
      default:
        frequencyMultiplier = 1 / 12;
        frequencyDescription = 'Monthly payout';
        paymentsPerYear = 12;
    }

    final periodicPayout = yearlyInterest * frequencyMultiplier;
    final effectiveRate = _calculateEffectiveRate(
      _interestRate,
      paymentsPerYear,
    );
    final realReturn = _interestRate - inflation;

    // Tax calculation (considering basic tax exemption)
    double yearlyTax = 0;
    String taxDescription = 'No tax applicable';

    if (yearlyInterest > 50000) {
      yearlyTax = (yearlyInterest - 50000) * 0.1; // 10% TDS above ₹50,000
      taxDescription = '10% TDS on interest above ₹50,000';
    }

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Interest Calculation',
          value: 0,
          isSection: true,
        ),
        CalculatorResult(
          label: 'Interest Rate',
          value: _interestRate,
          description: 'Current PO MIS rate',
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
            label: 'Real Value After 5 Years',
            value: _calculateRealValue(investment, inflation, 5),
            description: 'Principal value after inflation',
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
          label: 'Monthly Income Ratio',
          value: (periodicPayout / investment) * 100,
          description: 'Monthly return ratio',
          isPercentage: true,
          isCurrency: false,
        ),
        CalculatorResult(
          label: '5 Year Returns',
          value: yearlyInterest * 5,
          description: 'Total interest in 5 years',
        ),
        if (_isJointAccount && _jointHolderIncomeController.text.isNotEmpty)
          CalculatorResult(
            label: 'Joint Tax Liability',
            value: _calculateJointTaxLiability(yearlyInterest),
            description: 'Tax savings with joint holder',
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

  double _calculateRealValue(double principal, double inflation, int years) {
    return principal / pow(1 + (inflation / 100), years);
  }

  double _calculateJointTaxLiability(double yearlyInterest) {
    if (_jointHolderIncomeController.text.isEmpty) return 0;

    final jointIncome = double.parse(_jointHolderIncomeController.text);
    final singlePersonInterest = yearlyInterest / 2;
    double totalTax = 0;

    if (singlePersonInterest > 50000) {
      totalTax = (singlePersonInterest - 50000) * 0.1;
    }

    // Assuming joint holder has separate tax benefits
    if (jointIncome < 500000) {
      // Basic exemption limit
      totalTax *= 0.5; // Only primary holder's share is taxed
    }

    return totalTax;
  }

  @override
  Widget buildResults() {
    if (_results == null) {
      return const SizedBox.shrink();
    }

    return CalculatorResultsCard(results: _results!);
  }
}
