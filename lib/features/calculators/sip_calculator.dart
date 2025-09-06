import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class SIPCalculator extends CalculatorScreen {
  const SIPCalculator({super.key}) : super(title: 'SIP Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _SIPCalculatorState();
}

class _SIPCalculatorState extends CalculatorScreenState<SIPCalculator> {
  final _monthlyInvestmentController = TextEditingController();
  final _expectedReturnController = TextEditingController();
  final _timePeriodController = TextEditingController();

  List<CalculatorResult>? _results;

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Monthly Investment',
      prefix: '₹',
      controller: _monthlyInvestmentController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the monthly investment amount';
        }
        return null;
      },
      autofocus: true,
    ),
    CalculatorFormField(
      label: 'Expected Return Rate',
      suffix: '%',
      controller: _expectedReturnController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the expected return rate';
        }
        return null;
      },
    ),
    CalculatorFormField(
      label: 'Time Period',
      suffix: 'Years',
      controller: _timePeriodController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the time period';
        }
        return null;
      },
    ),
  ];

  @override
  void calculate() {
    final monthlyInvestment = double.parse(_monthlyInvestmentController.text);
    final expectedReturn = double.parse(_expectedReturnController.text);
    final timePeriod = int.parse(_timePeriodController.text);

    final monthlyRate = expectedReturn / (12 * 100);
    final months = timePeriod * 12;

    final maturityValue =
        monthlyInvestment *
        ((pow(1 + monthlyRate, months) - 1) / monthlyRate) *
        (1 + monthlyRate);

    final totalInvestment = monthlyInvestment * months;
    final totalReturns = maturityValue - totalInvestment;

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Total Investment',
          value: totalInvestment,
          description: '₹${_monthlyInvestmentController.text} × $months months',
        ),
        CalculatorResult(
          label: 'Total Returns',
          value: totalReturns,
          highlight: true,
          description: 'Returns earned on your investment',
        ),
        CalculatorResult(
          label: 'Maturity Value',
          value: maturityValue,
          description: 'Total value after $timePeriod years',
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
