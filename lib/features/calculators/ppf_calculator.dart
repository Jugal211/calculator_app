import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class PPFCalculator extends CalculatorScreen {
  const PPFCalculator({super.key}) : super(title: 'PPF Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _PPFCalculatorState();
}

class _PPFCalculatorState extends CalculatorScreenState<PPFCalculator> {
  final _yearlyInvestmentController = TextEditingController();
  final _interestRateController = TextEditingController(
    text: '7.1',
  ); // Current PPF rate
  final _timePeriodController = TextEditingController(
    text: '15',
  ); // Minimum PPF term

  List<CalculatorResult>? _results;

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Yearly Investment',
      prefix: '₹',
      controller: _yearlyInvestmentController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the yearly investment amount';
        }
        final amount = int.tryParse(value);
        if (amount == null || amount < 500) {
          return 'Minimum yearly investment is ₹500';
        }
        if (amount > 150000) {
          return 'Maximum yearly investment is ₹1,50,000';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Yearly deposit (Min: ₹500, Max: ₹1,50,000)',
    ),
    CalculatorFormField(
      label: 'Interest Rate',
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
      helperText: 'Current PPF interest rate is 7.1%',
    ),
    CalculatorFormField(
      label: 'Investment Period',
      suffix: 'Years',
      controller: _timePeriodController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the investment period';
        }
        final years = int.tryParse(value);
        if (years == null || years < 15) {
          return 'Minimum period is 15 years';
        }
        return null;
      },
      helperText: 'Minimum lock-in period is 15 years',
    ),
  ];

  @override
  void calculate() {
    final yearlyInvestment = double.parse(_yearlyInvestmentController.text);
    final ratePerAnnum = double.parse(_interestRateController.text);
    final timePeriod = int.parse(_timePeriodController.text);

    final rate = ratePerAnnum / 100;
    double totalAmount = 0;
    final totalInvestment = yearlyInvestment * timePeriod;

    // PPF interest is calculated on the minimum balance between 5th of each month
    // For simplicity, we'll assume yearly deposits at the start of each year
    for (int year = 1; year <= timePeriod; year++) {
      // Add this year's investment
      totalAmount += yearlyInvestment;
      // Add interest for this year
      totalAmount += totalAmount * rate;
    }

    final totalInterest = totalAmount - totalInvestment;
    final effectiveRate =
        ((pow(totalAmount / totalInvestment, 1 / timePeriod) - 1) * 100)
            .toDouble();

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Maturity Amount',
          value: totalAmount,
          highlight: true,
          description: 'Total value after $timePeriod years',
        ),
        CalculatorResult(
          label: 'Total Investment',
          value: totalInvestment,
          description: 'Total amount invested',
        ),
        CalculatorResult(
          label: 'Total Interest',
          value: totalInterest,
          description: 'Interest earned over $timePeriod years',
        ),
        CalculatorResult(
          label: 'Effective Annual Return',
          value: effectiveRate,
          isPercentage: true,
          description: 'Your actual annual return',
        ),
        CalculatorResult(
          label: 'Wealth Gain Ratio',
          value: totalAmount / totalInvestment,
          isPercentage: false,
          description: 'How many times your money grew',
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
