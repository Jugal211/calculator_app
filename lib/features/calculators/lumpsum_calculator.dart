import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class LumpsumCalculator extends CalculatorScreen {
  const LumpsumCalculator({super.key}) : super(title: 'Lumpsum Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _LumpsumCalculatorState();
}

class _LumpsumCalculatorState extends CalculatorScreenState<LumpsumCalculator> {
  final _investmentController = TextEditingController();
  final _expectedReturnController = TextEditingController();
  final _timePeriodController = TextEditingController();

  List<CalculatorResult>? _results;

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Investment Amount',
      prefix: '₹',
      controller: _investmentController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the investment amount';
        }
        return null;
      },
      autofocus: true,
      helperText: 'One-time investment amount',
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
          return 'Please enter the expected return rate';
        }
        return null;
      },
      helperText: 'Annual return rate',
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
      helperText: 'Investment duration',
    ),
  ];

  @override
  void calculate() {
    final investment = double.parse(_investmentController.text);
    final returnRate = double.parse(_expectedReturnController.text);
    final timePeriod = int.parse(_timePeriodController.text);

    // A = P(1 + r)^t
    // where A = Final amount, P = Principal, r = return rate, t = time in years
    final rate = returnRate / 100;
    final maturityAmount = investment * pow(1 + rate, timePeriod);
    final totalReturns = maturityAmount - investment;
    final absoluteReturn = (totalReturns / investment) * 100;

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Maturity Amount',
          value: maturityAmount,
          highlight: true,
          description: 'Total value after $timePeriod years',
        ),
        CalculatorResult(
          label: 'Total Returns',
          value: totalReturns,
          description: 'Gain on your investment',
        ),
        CalculatorResult(
          label: 'Invested Amount',
          value: investment,
          description: 'Your initial investment',
        ),
        CalculatorResult(
          label: 'Absolute Return',
          value: absoluteReturn,
          isPercentage: true,
          description: 'Total return on your investment',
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
