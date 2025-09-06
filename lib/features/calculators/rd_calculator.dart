import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class RDCalculator extends CalculatorScreen {
  const RDCalculator({super.key}) : super(title: 'RD Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _RDCalculatorState();
}

class _RDCalculatorState extends CalculatorScreenState<RDCalculator> {
  final _monthlyDepositController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _tenureController = TextEditingController();

  List<CalculatorResult>? _results;

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Monthly Deposit',
      prefix: '₹',
      controller: _monthlyDepositController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter monthly deposit amount';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Amount you will deposit each month',
    ),
    CalculatorFormField(
      label: 'Interest Rate (p.a.)',
      suffix: '%',
      controller: _interestRateController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the interest rate';
        }
        return null;
      },
      helperText: 'Annual interest rate',
    ),
    CalculatorFormField(
      label: 'Time Period',
      suffix: 'Years',
      controller: _tenureController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the time period';
        }
        return null;
      },
      helperText: 'Duration of deposit',
    ),
  ];

  @override
  void calculate() {
    final monthlyDeposit = double.parse(_monthlyDepositController.text);
    final ratePerAnnum = double.parse(_interestRateController.text);
    final tenure = int.parse(_tenureController.text);

    final monthlyRate = ratePerAnnum / (4 * 100); // Quarterly compounding
    final months = tenure * 12;
    final quarters = tenure * 4;

    double maturityAmount = 0;
    double balance = 0;
    int monthCounter = 0;

    // Calculate quarter by quarter
    for (int q = 0; q < quarters; q++) {
      for (int m = 0; m < 3; m++) {
        monthCounter++;
        if (monthCounter <= months) {
          balance += monthlyDeposit;
        }
      }
      // Add quarterly interest
      balance += (balance * monthlyRate);
    }

    maturityAmount = balance;
    final totalDeposit = monthlyDeposit * months;
    final totalInterest = maturityAmount - totalDeposit;
    final effectiveRate =
        ((pow(maturityAmount / totalDeposit, 1 / tenure) - 1) * 100).toDouble();

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Maturity Amount',
          value: maturityAmount,
          highlight: true,
          description: 'Total value after ${tenure} years',
        ),
        CalculatorResult(
          label: 'Total Deposit',
          value: totalDeposit,
          description: 'Total amount you deposited',
        ),
        CalculatorResult(
          label: 'Total Interest',
          value: totalInterest,
          description: 'Interest earned over ${tenure} years',
        ),
        CalculatorResult(
          label: 'Effective Annual Return',
          value: effectiveRate,
          isPercentage: true,
          description: 'Your actual annual return',
        ),
        CalculatorResult(
          label: 'Monthly Interest',
          value: totalInterest / months,
          description: 'Average interest earned per month',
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
