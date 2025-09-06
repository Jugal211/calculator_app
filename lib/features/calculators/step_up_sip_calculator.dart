import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class StepUpSIPCalculator extends CalculatorScreen {
  const StepUpSIPCalculator({super.key})
    : super(title: 'Step-up SIP Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _StepUpSIPCalculatorState();
}

class _StepUpSIPCalculatorState
    extends CalculatorScreenState<StepUpSIPCalculator> {
  final _monthlyInvestmentController = TextEditingController();
  final _annualIncreaseController = TextEditingController();
  final _expectedReturnController = TextEditingController();
  final _timePeriodController = TextEditingController();

  List<CalculatorResult>? _results;
  List<Map<String, double>>? _yearlyBreakdown;

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Starting Monthly Investment',
      prefix: '₹',
      controller: _monthlyInvestmentController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter starting monthly investment';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Initial monthly SIP amount',
    ),
    CalculatorFormField(
      label: 'Annual Increase',
      suffix: '%',
      controller: _annualIncreaseController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter annual increase percentage';
        }
        final increase = double.tryParse(value);
        if (increase != null && increase > 100) {
          return 'Annual increase should be less than 100%';
        }
        return null;
      },
      helperText: 'Yearly increase in SIP amount',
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
      helperText: 'Expected annual return on investment',
    ),
    CalculatorFormField(
      label: 'Investment Period',
      suffix: 'Years',
      controller: _timePeriodController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter investment period';
        }
        return null;
      },
      helperText: 'Total investment duration',
    ),
  ];

  @override
  void calculate() {
    final startingMonthlyInvestment = double.parse(
      _monthlyInvestmentController.text,
    );
    final annualIncrease = double.parse(_annualIncreaseController.text) / 100;
    final expectedReturn = double.parse(_expectedReturnController.text);
    final years = int.parse(_timePeriodController.text);

    final monthlyRate = expectedReturn / (12 * 100);
    double totalAmount = 0;
    double totalInvestment = 0;
    _yearlyBreakdown = [];

    // Calculate month by month
    for (int year = 0; year < years; year++) {
      double yearlyInvestment = 0;
      double yearlyReturns = 0;
      double currentMonthlyInvestment =
          startingMonthlyInvestment * pow(1 + annualIncrease, year);

      for (int month = 1; month <= 12; month++) {
        // Add monthly investment
        totalAmount += currentMonthlyInvestment;
        yearlyInvestment += currentMonthlyInvestment;
        totalInvestment += currentMonthlyInvestment;

        // Add returns
        double monthlyReturn = totalAmount * monthlyRate;
        totalAmount += monthlyReturn;
        yearlyReturns += monthlyReturn;
      }

      _yearlyBreakdown!.add({
        'year': (year + 1).toDouble(),
        'investment': yearlyInvestment,
        'returns': yearlyReturns,
        'balance': totalAmount,
        'monthlyInvestment': currentMonthlyInvestment,
      });
    }

    final totalReturns = totalAmount - totalInvestment;
    final finalMonthlyInvestment =
        startingMonthlyInvestment * pow(1 + annualIncrease, years - 1);
    final wealthGainRatio = totalAmount / totalInvestment;
    final xirr = (pow(totalAmount / totalInvestment, 1 / years) - 1) * 100;

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Final Amount',
          value: totalAmount,
          highlight: true,
          description: 'Total corpus after ${years} years',
        ),
        CalculatorResult(
          label: 'Total Investment',
          value: totalInvestment,
          description: 'Total amount invested',
        ),
        CalculatorResult(
          label: 'Total Returns',
          value: totalReturns,
          description: 'Total returns earned',
        ),
        CalculatorResult(
          label: 'Final Monthly SIP',
          value: finalMonthlyInvestment,
          description: 'SIP amount in final year',
        ),
        CalculatorResult(
          label: 'Wealth Gain Ratio',
          value: wealthGainRatio,
          description: 'Returns per rupee invested',
        ),
        CalculatorResult(
          label: 'XIRR',
          value: xirr.toDouble(),
          isPercentage: true,
          description: 'Internal rate of return',
        ),
      ];
    });
  }

  @override
  Widget buildResults() {
    if (_results == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalculatorResultsCard(results: _results!),
        if (_yearlyBreakdown != null) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Year-wise Breakdown',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  const SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Text(
                      'Swipe to see your investment growing year by year →',
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _yearlyBreakdown!.length,
                      itemBuilder: (context, index) {
                        final year = _yearlyBreakdown![index];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.all(4),
                          child: Container(
                            width: 160,
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Year ${year['year']!.toInt()}',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const Divider(),
                                Text(
                                  'Monthly SIP: ₹${year['monthlyInvestment']!.toInt()}',
                                ),
                                Text(
                                  'Investment: ₹${year['investment']!.toInt()}',
                                ),
                                Text('Returns: ₹${year['returns']!.toInt()}'),
                                const Divider(),
                                Text(
                                  'Balance: ₹${year['balance']!.toInt()}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
