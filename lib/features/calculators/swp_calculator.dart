import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class SWPCalculator extends CalculatorScreen {
  const SWPCalculator({super.key}) : super(title: 'SWP Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _SWPCalculatorState();
}

class _SWPCalculatorState extends CalculatorScreenState<SWPCalculator> {
  final _investmentAmountController = TextEditingController();
  final _monthlyWithdrawalController = TextEditingController();
  final _expectedReturnController = TextEditingController();
  final _timePeriodController = TextEditingController();

  List<CalculatorResult>? _results;

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Investment Amount',
      prefix: '₹',
      controller: _investmentAmountController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the investment amount';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Initial corpus amount',
    ),
    CalculatorFormField(
      label: 'Monthly Withdrawal',
      prefix: '₹',
      controller: _monthlyWithdrawalController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter monthly withdrawal amount';
        }
        return null;
      },
      helperText: 'Amount to withdraw each month',
    ),
    CalculatorFormField(
      label: 'Expected Return Rate (p.a.)',
      suffix: '%',
      controller: _expectedReturnController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter expected return rate';
        }
        return null;
      },
      helperText: 'Annual return rate on investment',
    ),
    CalculatorFormField(
      label: 'Time Period',
      suffix: 'Years',
      controller: _timePeriodController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter time period';
        }
        return null;
      },
      helperText: 'Duration of withdrawal plan',
    ),
  ];

  @override
  void calculate() {
    final initialAmount = double.parse(_investmentAmountController.text);
    final monthlyWithdrawal = double.parse(_monthlyWithdrawalController.text);
    final expectedReturn = double.parse(_expectedReturnController.text);
    final years = int.parse(_timePeriodController.text);

    final monthlyRate = expectedReturn / (12 * 100);
    final months = years * 12;

    double balance = initialAmount;
    double totalWithdrawal = 0;
    List<double> yearEndBalances = [];

    // Calculate month by month
    for (int m = 1; m <= months; m++) {
      // Add monthly returns
      balance += (balance * monthlyRate);
      // Deduct monthly withdrawal
      balance -= monthlyWithdrawal;
      totalWithdrawal += monthlyWithdrawal;

      // Store year-end balance
      if (m % 12 == 0) {
        yearEndBalances.add(balance);
      }
    }

    final effectiveReturn =
        ((pow(balance / initialAmount, 1 / years) - 1) * 100).toDouble();
    final sustainabilityYears =
        (balance > 0 ? years : (totalWithdrawal / (monthlyWithdrawal * 12)))
            .toDouble();

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Final Balance',
          value: balance,
          highlight: true,
          description: 'Remaining corpus after ${years} years',
        ),
        CalculatorResult(
          label: 'Total Withdrawal',
          value: totalWithdrawal,
          description: 'Total amount withdrawn',
        ),
        CalculatorResult(
          label: 'Effective Return',
          value: effectiveReturn,
          isPercentage: true,
          description: 'Actual returns after withdrawals',
        ),
        CalculatorResult(
          label: 'Sustainability (Years)',
          value: sustainabilityYears,
          description: 'Expected years corpus will last',
        ),
        CalculatorResult(
          label: 'Annual Withdrawal',
          value: monthlyWithdrawal * 12,
          description: 'Yearly withdrawal amount',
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
