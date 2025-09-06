import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class CompoundInterestCalculator extends CalculatorScreen {
  const CompoundInterestCalculator({super.key})
    : super(title: 'Compound Interest Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() =>
      _CompoundInterestCalculatorState();
}

class _CompoundInterestCalculatorState
    extends CalculatorScreenState<CompoundInterestCalculator> {
  final _principalController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _timePeriodController = TextEditingController();
  final _compoundingController = TextEditingController(
    text: '1',
  ); // Annual by default

  List<CalculatorResult>? _results;

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Principal Amount',
      prefix: '₹',
      controller: _principalController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the principal amount';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Initial investment amount',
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
      controller: _timePeriodController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the time period';
        }
        return null;
      },
      helperText: 'Investment duration',
    ),
    CalculatorFormField(
      label: 'Compounding Frequency',
      controller: _compoundingController,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter compounding frequency';
        }
        final freq = int.tryParse(value);
        if (freq == null || freq < 1 || freq > 12) {
          return 'Enter a value between 1 and 12';
        }
        return null;
      },
      helperText: '1=Annually, 2=Semi-annually, 4=Quarterly, 12=Monthly',
    ),
  ];

  @override
  void calculate() {
    final principal = double.parse(_principalController.text);
    final ratePerAnnum = double.parse(_interestRateController.text);
    final timePeriod = double.parse(_timePeriodController.text);
    final compoundingFrequency = int.parse(_compoundingController.text);

    // A = P(1 + r/n)^(nt)
    // where A = Final amount, P = Principal, r = interest rate
    // n = compounding frequency, t = time
    final rate = ratePerAnnum / 100;
    final compoundingPeriods = compoundingFrequency * timePeriod;

    final maturityAmount =
        principal * pow(1 + (rate / compoundingFrequency), compoundingPeriods);

    final totalInterest = maturityAmount - principal;
    final effectiveRate =
        ((pow(maturityAmount / principal, 1 / timePeriod) - 1) * 100)
            .toDouble();

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Final Amount',
          value: maturityAmount,
          highlight: true,
          description: 'Total value after $timePeriod years',
        ),
        CalculatorResult(
          label: 'Total Interest',
          value: totalInterest,
          description: 'Interest earned over the period',
        ),
        CalculatorResult(
          label: 'Initial Investment',
          value: principal,
          description: 'Your principal amount',
        ),
        CalculatorResult(
          label: 'Effective Annual Rate',
          value: effectiveRate,
          isPercentage: true,
          description: 'True annual yield with compounding',
        ),
        CalculatorResult(
          label: 'Growth Multiple',
          value: maturityAmount / principal,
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
