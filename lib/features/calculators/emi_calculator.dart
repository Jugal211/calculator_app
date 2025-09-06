import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class EMICalculator extends CalculatorScreen {
  const EMICalculator({super.key}) : super(title: 'EMI Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _EMICalculatorState();
}

class _EMICalculatorState extends CalculatorScreenState<EMICalculator> {
  final _loanAmountController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _tenureController = TextEditingController();

  List<CalculatorResult>? _results;

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Loan Amount',
      prefix: '₹',
      controller: _loanAmountController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the loan amount';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Total amount you want to borrow',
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
      label: 'Loan Tenure',
      suffix: 'Years',
      controller: _tenureController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the loan tenure';
        }
        return null;
      },
      helperText: 'Duration of the loan',
    ),
  ];

  @override
  void calculate() {
    final principal = double.parse(_loanAmountController.text);
    final ratePerAnnum = double.parse(_interestRateController.text);
    final tenureInYears = int.parse(_tenureController.text);

    // Convert annual rate to monthly rate
    final ratePerMonth = ratePerAnnum / (12 * 100);
    final tenureInMonths = tenureInYears * 12;

    // EMI = P * r * (1 + r)^n / ((1 + r)^n - 1)
    // where P = Principal, r = monthly rate, n = number of months
    final emi =
        principal *
        ratePerMonth *
        pow(1 + ratePerMonth, tenureInMonths) /
        (pow(1 + ratePerMonth, tenureInMonths) - 1);

    final totalAmount = emi * tenureInMonths;
    final totalInterest = totalAmount - principal;

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Monthly EMI',
          value: emi,
          highlight: true,
          description: 'Your monthly installment amount',
        ),
        CalculatorResult(
          label: 'Total Interest',
          value: totalInterest,
          description: 'Total interest you will pay over $tenureInYears years',
        ),
        CalculatorResult(
          label: 'Total Payment',
          value: totalAmount,
          description: 'Total amount you will pay (Principal + Interest)',
        ),
        CalculatorResult(
          label: 'Interest to Principal Ratio',
          value: (totalInterest / principal) * 100,
          isPercentage: true,
          description:
              'How much you pay in interest compared to your principal',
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
