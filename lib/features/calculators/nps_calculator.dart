import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class NPSCalculator extends CalculatorScreen {
  const NPSCalculator({super.key}) : super(title: 'NPS Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _NPSCalculatorState();
}

class _NPSCalculatorState extends CalculatorScreenState<NPSCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _monthlyInvestmentController = TextEditingController();
  final _currentAgeController = TextEditingController();
  final _employerContributionController = TextEditingController();
  final _expectedReturnController = TextEditingController(text: '10');
  final _inflationRateController = TextEditingController(text: '6');
  final _taxBracketController = TextEditingController();

  bool _isEmployed = false;
  bool _showInflationImpact = false;
  bool _showTaxBenefits = false;

  List<CalculatorResult>? _results;

  final _assetAllocation = {
    'Equity': 0.75,
    'Corporate Bonds': 0.15,
    'Government Securities': 0.10,
  };

  @override
  void dispose() {
    _monthlyInvestmentController.dispose();
    _currentAgeController.dispose();
    _employerContributionController.dispose();
    _expectedReturnController.dispose();
    _inflationRateController.dispose();
    _taxBracketController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Monthly Investment',
      prefix: '₹',
      controller: _monthlyInvestmentController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter monthly investment';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Your monthly contribution',
    ),
    CalculatorFormField(
      label: 'Current Age',
      controller: _currentAgeController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter current age';
        }
        final age = int.tryParse(value) ?? 0;
        if (age < 18) {
          return 'Minimum age is 18 years';
        }
        if (age > 60) {
          return 'Maximum age is 60 years';
        }
        return null;
      },
      helperText: 'Your current age (18-60 years)',
    ),
    CalculatorFormField(
      label: 'Employer Contribution',
      controller: TextEditingController(),
      trailing: Switch(
        value: _isEmployed,
        onChanged: (value) => setState(() => _isEmployed = value),
      ),
      enabled: false,
      helperText: 'Include employer contribution',
    ),
    if (_isEmployed)
      CalculatorFormField(
        label: 'Monthly Employer Contribution',
        prefix: '₹',
        controller: _employerContributionController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter employer contribution';
          }
          return null;
        },
        helperText: 'Employer\'s monthly contribution',
      ),
    CalculatorFormField(
      label: 'Expected Return (p.a.)',
      suffixWidget: Text('%'),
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
      helperText: 'Expected annual return rate',
    ),
    CalculatorFormField(
      label: 'Consider Inflation',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showInflationImpact,
        onChanged: (value) => setState(() => _showInflationImpact = value),
      ),
      enabled: false,
      helperText: 'Show inflation-adjusted returns',
    ),
    if (_showInflationImpact)
      CalculatorFormField(
        label: 'Inflation Rate',
        suffixWidget: Text('%'),
        controller: _inflationRateController,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter inflation rate';
          }
          return null;
        },
        helperText: 'Expected annual inflation rate',
      ),
    CalculatorFormField(
      label: 'Calculate Tax Benefits',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showTaxBenefits,
        onChanged: (value) => setState(() => _showTaxBenefits = value),
      ),
      enabled: false,
      helperText: 'Show tax benefits under Sec 80CCD',
    ),
    if (_showTaxBenefits)
      CalculatorFormField(
        label: 'Tax Bracket',
        suffixWidget: Text('%'),
        controller: _taxBracketController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter tax bracket';
          }
          final taxRate = int.tryParse(value) ?? 0;
          if (taxRate > 42) {
            return 'Maximum tax rate is 42%';
          }
          return null;
        },
        helperText: 'Your income tax slab rate',
      ),
  ];

  @override
  void calculate() {
    if (!_formKey.currentState!.validate()) return;

    final monthlyInvestment = double.parse(_monthlyInvestmentController.text);
    final currentAge = int.parse(_currentAgeController.text);
    final expectedReturn = double.parse(_expectedReturnController.text) / 100;
    final monthlyRate = expectedReturn / 12;
    final yearsToRetirement = 60 - currentAge;
    final months = yearsToRetirement * 12;

    double employerContribution = 0;
    if (_isEmployed && _employerContributionController.text.isNotEmpty) {
      employerContribution = double.parse(_employerContributionController.text);
    }

    final totalMonthlyInvestment = monthlyInvestment + employerContribution;
    final totalInvestedAmount = totalMonthlyInvestment * months;

    // Calculate corpus using SIP formula
    final maturityAmount =
        totalMonthlyInvestment *
        ((pow(1 + monthlyRate, months) - 1) / monthlyRate) *
        (1 + monthlyRate);

    // Calculate tax benefits
    double? taxSavings;
    if (_showTaxBenefits && _taxBracketController.text.isNotEmpty) {
      final taxRate = double.parse(_taxBracketController.text) / 100;

      // Employee contribution - 80CCD(1) - Up to 10% of salary or Rs. 1.5L
      final employee80CCD1 = min(monthlyInvestment * 12, 150000.0);

      // Additional NPS - 80CCD(1B) - Up to Rs. 50,000
      final additional80CCD1B = min(
        monthlyInvestment * 12 - employee80CCD1,
        50000.0,
      );

      // Employer contribution - 80CCD(2) - Up to 10% of salary
      final employer80CCD2 = employerContribution * 12;

      // Calculate total tax savings
      taxSavings =
          (employee80CCD1 + additional80CCD1B + employer80CCD2) * taxRate;
    }

    // Calculate inflation adjusted values
    double? realReturns;
    double? inflationAdjustedCorpus;
    if (_showInflationImpact) {
      final inflationRate = double.parse(_inflationRateController.text) / 100;
      inflationAdjustedCorpus =
          maturityAmount / pow(1 + inflationRate, yearsToRetirement);
      realReturns = ((1 + expectedReturn) / (1 + inflationRate) - 1) * 100;
    }

    // Calculate expected monthly pension (assuming 60% corpus for annuity)
    final annuityCorpus = maturityAmount * 0.6; // 60% mandatory annuity
    final monthlyPension =
        annuityCorpus * 0.06 / 12; // Assuming 6% annuity rate

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Monthly Investment',
          value: totalMonthlyInvestment,
          highlight: true,
          description: 'Your total monthly contribution',
        ),
        if (_isEmployed) ...[
          CalculatorResult(
            label: 'Your Contribution',
            value: monthlyInvestment,
            description: 'Your monthly investment',
          ),
          CalculatorResult(
            label: 'Employer Contribution',
            value: employerContribution,
            description: 'Employer\'s monthly contribution',
          ),
        ],
        CalculatorResult(
          label: 'Years to Retirement',
          value: yearsToRetirement.toDouble(),
          description: 'Time until age 60',
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Total Investment',
          value: totalInvestedAmount,
          description: 'Total amount invested till retirement',
        ),
        CalculatorResult(
          label: 'Expected Corpus',
          value: maturityAmount,
          highlight: true,
          description: 'Total amount at retirement',
        ),
        if (_showInflationImpact && realReturns != null) ...[
          CalculatorResult(
            label: 'Real Returns (p.a.)',
            value: realReturns,
            description: 'Returns adjusted for inflation',
            isPercentage: true,
            isCurrency: false,
          ),
          CalculatorResult(
            label: 'Today\'s Value',
            value: inflationAdjustedCorpus!,
            description: 'Corpus value in today\'s money',
            highlight: true,
          ),
        ],
        CalculatorResult(
          label: 'Lump Sum Available',
          value: maturityAmount * 0.4,
          description: '40% tax-free withdrawal',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Annuity Corpus',
          value: annuityCorpus,
          description: '60% mandatory for pension',
        ),
        CalculatorResult(
          label: 'Expected Monthly Pension',
          value: monthlyPension,
          description: 'Estimated monthly pension (6% p.a.)',
          highlight: true,
        ),
        if (_showTaxBenefits && taxSavings != null) ...[
          CalculatorResult(
            label: 'Annual Tax Savings',
            value: taxSavings,
            description: 'Tax benefit under Sec 80CCD',
            highlight: true,
          ),
          CalculatorResult(
            label: 'Net Investment Cost',
            value: totalInvestedAmount - (taxSavings * yearsToRetirement),
            description: 'Investment after tax benefits',
          ),
        ],
        CalculatorResult(
          label: 'Asset Allocation',
          value: 0,
          isSection: true,
          description: 'Recommended portfolio mix',
        ),
        ...(_assetAllocation.entries.map(
          (entry) => CalculatorResult(
            label: entry.key,
            value: entry.value * 100,
            description: 'Allocation ${(entry.value * 100).toInt()}%',
            isPercentage: true,
            isCurrency: false,
          ),
        )),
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
