import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class SSYCalculator extends CalculatorScreen {
  const SSYCalculator({super.key})
    : super(title: 'Sukanya Samriddhi Yojana Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _SSYCalculatorState();
}

class _SSYCalculatorState extends ConsumerState<SSYCalculator> {
  final _yearlyDepositController = TextEditingController();
  final _girlAgeController = TextEditingController();
  final _interestRateController = TextEditingController(
    text: '8.0',
  ); // Current SSY rate

  List<CalculatorResult>? _results;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sukanya Samriddhi Yojana Calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          child: Column(
            children: [
              ...fields.map(
                (field) => Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: TextFormField(
                    controller: field.controller,
                    decoration: InputDecoration(
                      labelText: field.label,
                      prefixText: field.prefix,
                      suffixText: field.suffix,
                      helperText: field.helperText,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: field.inputFormatters,
                    validator: field.validator,
                    autofocus: field.autofocus,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: calculate,
                child: const Text('Calculate'),
              ),
              const SizedBox(height: 16),
              buildResults(),
            ],
          ),
        ),
      ),
    );
  }

  // Move from @override since we're now implementing directly
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Yearly Deposit',
      prefix: '₹',
      controller: _yearlyDepositController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter yearly deposit amount';
        }
        final amount = int.tryParse(value);
        if (amount == null || amount < 250) {
          return 'Minimum yearly deposit is ₹250';
        }
        if (amount > 150000) {
          return 'Maximum yearly deposit is ₹1,50,000';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Yearly deposit (Min: ₹250, Max: ₹1,50,000)',
    ),
    CalculatorFormField(
      label: 'Girl\'s Age',
      suffix: 'Years',
      controller: _girlAgeController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter girl\'s age';
        }
        final age = int.tryParse(value);
        if (age == null || age > 10) {
          return 'Maximum eligible age is 10 years';
        }
        return null;
      },
      helperText: 'Girl\'s current age (Max: 10 years)',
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
          return 'Please enter interest rate';
        }
        return null;
      },
      helperText: 'Current SSY interest rate',
    ),
  ];

  void calculate() {
    final yearlyDeposit = double.parse(_yearlyDepositController.text);
    final girlAge = int.parse(_girlAgeController.text);
    final interestRate = double.parse(_interestRateController.text);

    final depositYears = 15; // Fixed 15 years deposit period
    final maturityYears = 21; // Account matures when girl turns 21

    double balance = 0;
    double totalDeposit = 0;
    List<Map<String, double>> yearlyBreakdown = [];

    // Calculate year by year
    for (int year = 1; year <= maturityYears - girlAge; year++) {
      // Add yearly deposit for first 15 years
      if (year <= depositYears) {
        balance += yearlyDeposit;
        totalDeposit += yearlyDeposit;
      }

      // Add yearly interest
      double interest = balance * (interestRate / 100);
      balance += interest;

      yearlyBreakdown.add({
        'year': year.toDouble(),
        'balance': balance,
        'deposit': year <= depositYears ? yearlyDeposit : 0,
        'interest': interest,
      });
    }

    final totalInterest = balance - totalDeposit;
    final effectiveRate =
        ((pow(balance / totalDeposit, 1.0 / depositYears) - 1) * 100)
            .toDouble();

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Maturity Amount',
          value: balance,
          highlight: true,
          description: 'Total value at age 21',
        ),
        CalculatorResult(
          label: 'Total Deposit',
          value: totalDeposit,
          description: 'Total amount deposited over ${depositYears} years',
        ),
        CalculatorResult(
          label: 'Total Interest',
          value: totalInterest,
          description: 'Interest earned till maturity',
        ),
        CalculatorResult(
          label: 'Lock-in Period',
          value: 21 - girlAge.toDouble(),
          description: 'Years until maturity',
        ),
        CalculatorResult(
          label: 'Effective Return',
          value: effectiveRate,
          isPercentage: true,
          description: 'Annualized return on investment',
        ),
        CalculatorResult(
          label: 'Yearly Interest',
          value: totalInterest / (21 - girlAge),
          description: 'Average interest earned per year',
        ),
      ];
    });
  }

  Widget buildResults() {
    if (_results == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalculatorResultsCard(results: _results!),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SSY Account Features',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text('• Can be opened until girl child turns 10 years'),
                const Text(
                  '• Deposits allowed for 15 years from account opening',
                ),
                const Text('• Account matures when girl turns 21 years'),
                const Text('• Partial withdrawal allowed after girl turns 18'),
                const Text('• Tax benefits under Section 80C'),
                const Text('• Interest earned is tax-free'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
