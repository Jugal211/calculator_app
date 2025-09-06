import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class SimpleInterestCalculator extends CalculatorScreen {
  const SimpleInterestCalculator({super.key})
    : super(title: 'Simple Interest Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() =>
      _SimpleInterestCalculatorState();
}

class _SimpleInterestCalculatorState
    extends CalculatorScreenState<SimpleInterestCalculator> {
  final _principalController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _timePeriodController = TextEditingController();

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
      helperText: 'Initial amount',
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
      helperText: 'Duration in years (can be decimal)',
    ),
  ];

  @override
  void calculate() {
    final principal = double.parse(_principalController.text);
    final ratePerAnnum = double.parse(_interestRateController.text);
    final timePeriod = double.parse(_timePeriodController.text);

    // Simple Interest = (P × R × T) / 100
    // where P = Principal, R = Rate per annum, T = Time in years
    final interest = (principal * ratePerAnnum * timePeriod) / 100;
    final maturityAmount = principal + interest;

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
          value: interest,
          description: 'Interest earned over the period',
        ),
        CalculatorResult(
          label: 'Initial Amount',
          value: principal,
          description: 'Your principal amount',
        ),
        CalculatorResult(
          label: 'Annual Interest',
          value: interest / timePeriod,
          description: 'Interest earned per year',
        ),
        CalculatorResult(
          label: 'Return on Investment',
          value: (interest / principal) * 100,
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
