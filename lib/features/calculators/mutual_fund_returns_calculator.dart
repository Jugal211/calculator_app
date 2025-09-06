import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class MutualFundReturnsCalculator extends CalculatorScreen {
  const MutualFundReturnsCalculator({super.key})
    : super(title: 'Mutual Fund Returns');

  @override
  ConsumerState<CalculatorScreen> createState() =>
      _MutualFundReturnsCalculatorState();
}

class _MutualFundReturnsCalculatorState
    extends CalculatorScreenState<MutualFundReturnsCalculator> {
  final _lumpsumAmountController = TextEditingController();
  final _monthlyInvestmentController = TextEditingController();
  final _expectedReturnController = TextEditingController();
  final _expenseRatioController = TextEditingController(text: '1');
  final _timePeriodController = TextEditingController();
  final _exitLoadController = TextEditingController(text: '0');

  List<CalculatorResult>? _results;

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Lumpsum Amount (Optional)',
      prefix: '₹',
      controller: _lumpsumAmountController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return null; // Optional field
        }
        if (value.isEmpty && _monthlyInvestmentController.text.isEmpty) {
          return 'Enter either lumpsum or monthly investment';
        }
        return null;
      },
      autofocus: true,
      helperText: 'One-time investment amount',
    ),
    CalculatorFormField(
      label: 'Monthly SIP Amount (Optional)',
      prefix: '₹',
      controller: _monthlyInvestmentController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return null; // Optional field
        }
        if (value.isEmpty && _lumpsumAmountController.text.isEmpty) {
          return 'Enter either lumpsum or monthly investment';
        }
        return null;
      },
      helperText: 'Monthly investment amount',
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
      helperText: 'Annual return rate before expenses',
    ),
    CalculatorFormField(
      label: 'Expense Ratio',
      suffix: '%',
      controller: _expenseRatioController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter expense ratio';
        }
        final ratio = double.tryParse(value);
        if (ratio != null && ratio > 2.5) {
          return 'Expense ratio is usually below 2.5%';
        }
        return null;
      },
      helperText: 'Fund\'s annual expense ratio',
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
      helperText: 'Investment duration',
    ),
    CalculatorFormField(
      label: 'Exit Load',
      suffix: '%',
      controller: _exitLoadController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter exit load';
        }
        return null;
      },
      helperText: 'Exit load if applicable',
    ),
  ];

  @override
  void calculate() {
    final lumpsum = double.tryParse(_lumpsumAmountController.text) ?? 0;
    final monthlyInvestment =
        double.tryParse(_monthlyInvestmentController.text) ?? 0;
    final expectedReturn = double.parse(_expectedReturnController.text);
    final expenseRatio = double.parse(_expenseRatioController.text);
    final years = int.parse(_timePeriodController.text);
    final exitLoad = double.parse(_exitLoadController.text);

    // Adjust return rate for expenses
    final netReturnRate = expectedReturn - expenseRatio;
    final monthlyRate = netReturnRate / (12 * 100);
    final months = years * 12;

    // Calculate lumpsum component
    double lumpsumValue = lumpsum * pow(1 + (netReturnRate / 100), years);

    // Calculate SIP component using FV of regular payment formula
    double sipAmount = 0;
    if (monthlyInvestment > 0) {
      sipAmount =
          monthlyInvestment *
          ((pow(1 + monthlyRate, months) - 1) / monthlyRate) *
          (1 + monthlyRate);
    }

    final totalInvestment = lumpsum + (monthlyInvestment * months);
    final totalValue = lumpsumValue + sipAmount;
    final valueAfterExitLoad = totalValue * (1 - exitLoad / 100);
    final absoluteReturns = ((valueAfterExitLoad / totalInvestment) - 1) * 100;
    final xirr =
        (pow(valueAfterExitLoad / totalInvestment, 1 / years) - 1) * 100;

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Final Amount',
          value: valueAfterExitLoad,
          highlight: true,
          description: 'Total value after ${years} years',
        ),
        CalculatorResult(
          label: 'Total Investment',
          value: totalInvestment,
          description: 'Total amount invested',
        ),
        CalculatorResult(
          label: 'Net Returns',
          value: valueAfterExitLoad - totalInvestment,
          description: 'Total returns earned',
        ),
        CalculatorResult(
          label: 'Absolute Returns',
          value: absoluteReturns.toDouble(),
          isPercentage: true,
          description: 'Total percentage returns',
        ),
        CalculatorResult(
          label: 'XIRR',
          value: xirr.toDouble(),
          isPercentage: true,
          description: 'Annualized return rate',
        ),
        CalculatorResult(
          label: 'Impact of Expenses',
          value: (totalValue * expenseRatio * years / 100).toDouble(),
          description: 'Total expense charges',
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
