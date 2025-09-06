import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class FDCalculator extends CalculatorScreen {
  const FDCalculator({super.key}) : super(title: 'FD Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _FDCalculatorState();
}

class _FDCalculatorState extends CalculatorScreenState<FDCalculator> {
  final _principalController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _tenureController = TextEditingController();
  final _compoundingController = TextEditingController(
    text: '4',
  ); // Quarterly default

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
      helperText: 'Amount you want to deposit',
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
      label: 'Tenure',
      suffix: 'Years',
      controller: _tenureController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the tenure';
        }
        return null;
      },
      helperText: 'Duration of deposit (can be decimal)',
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
    final tenureInYears = double.parse(_tenureController.text);
    final compoundingFrequency = int.parse(_compoundingController.text);

    // A = P(1 + r/n)^(nt)
    // where A = Final amount, P = Principal, r = interest rate
    // n = compounding frequency, t = time in years
    final rate = ratePerAnnum / 100;
    final compoundingPeriods = compoundingFrequency * tenureInYears;

    final maturityAmount =
        principal * pow(1 + (rate / compoundingFrequency), compoundingPeriods);

    final totalInterest = maturityAmount - principal;
    final effectiveRate =
        ((pow(maturityAmount / principal, 1 / tenureInYears) - 1) * 100)
            .toDouble();

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Maturity Amount',
          value: maturityAmount,
          highlight: true,
          description: 'Total amount you will receive at maturity',
        ),
        CalculatorResult(
          label: 'Total Interest',
          value: totalInterest,
          description: 'Interest earned over $tenureInYears years',
        ),
        CalculatorResult(
          label: 'Effective Annual Rate',
          value: effectiveRate,
          isPercentage: true,
          description: 'Actual annual return considering compounding',
        ),
        CalculatorResult(
          label: 'Monthly Interest',
          value: totalInterest / (tenureInYears * 12),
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
