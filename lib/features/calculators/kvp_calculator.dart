import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class KVPCalculator extends CalculatorScreen {
  const KVPCalculator({super.key}) : super(title: 'KVP Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _KVPCalculatorState();
}

class _KVPCalculatorState extends CalculatorScreenState<KVPCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _investmentAmountController = TextEditingController();
  final _expectedInflationController = TextEditingController(text: '6');
  final _taxBracketController = TextEditingController(text: '30');

  bool _isMultipleCertificates = false;
  bool _showRealReturns = false;
  bool _showTaxBenefits = false;
  String _certificateType = 'Single'; // Single or Multiple

  // Current KVP rate and doubling period (update as per latest rates)
  final double _interestRate = 7.5;
  final int _doublingPeriodMonths = 120; // 10 years

  List<CalculatorResult>? _results;

  @override
  void dispose() {
    _investmentAmountController.dispose();
    _expectedInflationController.dispose();
    _taxBracketController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Investment Amount',
      prefix: '₹',
      controller: _investmentAmountController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter investment amount';
        }
        final amount = int.tryParse(value) ?? 0;
        if (amount < 1000) {
          return 'Minimum investment is ₹1,000';
        }
        if (amount % 100 != 0) {
          return 'Amount should be in multiples of ₹100';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Amount to invest (Min: ₹1,000)',
    ),
    CalculatorFormField(
      label: 'Certificate Type',
      controller: TextEditingController(),
      suffixWidget: DropdownButton<String>(
        value: _certificateType,
        items: ['Single', 'Multiple']
            .map((type) => DropdownMenuItem(value: type, child: Text(type)))
            .toList(),
        onChanged: (value) => setState(() {
          _certificateType = value!;
          _isMultipleCertificates = value == 'Multiple';
        }),
      ),
      enabled: false,
      helperText: 'Single or multiple certificates',
    ),
    CalculatorFormField(
      label: 'Show Tax Benefits',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showTaxBenefits,
        onChanged: (value) => setState(() => _showTaxBenefits = value),
      ),
      enabled: false,
      helperText: 'Calculate tax implications',
    ),
    if (_showTaxBenefits)
      CalculatorFormField(
        label: 'Tax Bracket',
        suffix: '%',
        controller: _taxBracketController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter tax bracket';
          }
          final rate = int.tryParse(value) ?? 0;
          if (rate <= 0 || rate > 42) {
            return 'Enter valid tax rate (1-42%)';
          }
          return null;
        },
        helperText: 'Your income tax slab rate',
      ),
    CalculatorFormField(
      label: 'Show Real Returns',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showRealReturns,
        onChanged: (value) => setState(() => _showRealReturns = value),
      ),
      enabled: false,
      helperText: 'Account for inflation',
    ),
    if (_showRealReturns)
      CalculatorFormField(
        label: 'Expected Inflation',
        suffix: '%',
        controller: _expectedInflationController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        helperText: 'Annual inflation rate',
      ),
  ];

  @override
  void calculate() {
    if (!_formKey.currentState!.validate()) return;

    // Parse input values
    final investment = double.parse(_investmentAmountController.text);
    final inflation = _showRealReturns
        ? double.tryParse(_expectedInflationController.text) ?? 6.0
        : 0.0;
    final taxBracket = _showTaxBenefits
        ? double.tryParse(_taxBracketController.text) ?? 30.0
        : 0.0;

    // Calculate maturity amount (doubles the investment)
    final maturityAmount = investment * 2;
    final totalInterest = maturityAmount - investment;

    // Calculate CAGR (Compound Annual Growth Rate)
    final years = _doublingPeriodMonths / 12;
    final cagr = (pow(2, 1 / years) - 1) * 100;

    // Calculate real returns
    final realReturn = cagr - inflation;

    // Calculate yearly interest breakdown
    final yearlyBreakdown = List.generate(years.ceil(), (year) {
      final amount = investment * pow(1 + (cagr / 100), year + 1);
      final previousAmount = investment * pow(1 + (cagr / 100), year);
      return {
        'year': year + 1,
        'amount': amount,
        'interest': amount - previousAmount,
      };
    });

    // Tax calculations
    double yearlyTaxableInterest = yearlyBreakdown.first['interest'] as double;
    double totalTax = 0;
    if (_showTaxBenefits) {
      totalTax = yearlyTaxableInterest * (taxBracket / 100);
    }

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Investment Summary',
          value: 0,
          isSection: true,
        ),
        CalculatorResult(
          label: 'Doubling Period',
          value: years,
          description: '$_doublingPeriodMonths months',
          isCurrency: false,
          highlight: true,
        ),
        CalculatorResult(
          label: 'Annual Growth Rate',
          value: cagr.toDouble(),
          description: 'Effective interest rate',
          isPercentage: true,
          isCurrency: false,
          highlight: true,
        ),
        CalculatorResult(
          label: 'Maturity Amount',
          value: maturityAmount,
          description: 'Double the investment',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Total Interest',
          value: totalInterest,
          description: 'Interest earned at maturity',
          highlight: true,
        ),
        if (_showRealReturns) ...[
          CalculatorResult(
            label: 'Real Return',
            value: realReturn,
            description: 'Return adjusted for inflation',
            isPercentage: true,
            isCurrency: false,
            highlight: realReturn > 0,
          ),
          CalculatorResult(
            label: 'Real Value at Maturity',
            value: _calculateRealValue(maturityAmount, inflation, years),
            description: 'Maturity value after inflation',
          ),
        ],
        if (_showTaxBenefits) ...[
          CalculatorResult(
            label: 'Tax Implications',
            value: 0,
            isSection: true,
          ),
          CalculatorResult(
            label: 'Annual Taxable Interest',
            value: yearlyTaxableInterest,
            description: 'Interest taxable each year',
          ),
          CalculatorResult(
            label: 'Tax Outflow',
            value: totalTax,
            description: 'Annual tax on interest',
          ),
          CalculatorResult(
            label: 'Net Annual Return',
            value: (yearlyTaxableInterest - totalTax) / investment * 100,
            description: 'Return after tax',
            isPercentage: true,
            isCurrency: false,
          ),
        ],
        CalculatorResult(
          label: 'Year-wise Breakdown',
          value: 0,
          isSection: true,
        ),
        ...yearlyBreakdown.map(
          (year) => CalculatorResult(
            label: 'Year ${year['year']}',
            value: year['interest'] as double,
            description:
                'Balance: ₹${(year['amount'] as double).toStringAsFixed(2)}',
          ),
        ),
        if (_isMultipleCertificates) ...[
          CalculatorResult(
            label: 'Investment Strategy',
            value: 0,
            isSection: true,
          ),
          CalculatorResult(
            label: 'Suggested Split',
            value: investment / 2,
            description: 'Create 2 certificates for better liquidity',
            highlight: true,
          ),
          CalculatorResult(
            label: 'Staggered Investment',
            value: investment / 4,
            description: 'Quarterly investment plan',
          ),
        ],
      ];
    });
  }

  double _calculateRealValue(
    double futureValue,
    double inflation,
    double years,
  ) {
    return futureValue / pow(1 + (inflation / 100), years);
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
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'KVP Features',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text('• Investment doubles in 10 years'),
                Text('• No maximum investment limit'),
                Text('• Available in denominations of ₹1000'),
                Text('• Interest is taxable yearly'),
                Text('• Transferable across post offices'),
                Text('• Can be pledged as security'),
                Text('• Premature withdrawal allowed after 2.5 years'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
