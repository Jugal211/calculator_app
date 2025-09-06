import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class ELSSCalculator extends CalculatorScreen {
  const ELSSCalculator({super.key}) : super(title: 'ELSS Calculator');

  @override
  State<CalculatorScreen> createState() => _ELSSCalculatorState();
}

class _ELSSCalculatorState extends CalculatorScreenState<ELSSCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _investmentAmountController = TextEditingController();
  final _expectedReturnController = TextEditingController();
  final _investmentPeriodController = TextEditingController();
  final _inflationRateController = TextEditingController(text: '6');
  final _taxBracketController = TextEditingController();
  final _monthlyInvestmentController = TextEditingController();

  bool _isMonthlyInvestment = false;
  bool _showInflationImpact = false;
  bool _showTaxBenefits = false;

  List<CalculatorResult>? _results;

  @override
  void dispose() {
    _investmentAmountController.dispose();
    _expectedReturnController.dispose();
    _investmentPeriodController.dispose();
    _inflationRateController.dispose();
    _taxBracketController.dispose();
    _monthlyInvestmentController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Investment Type',
      controller: TextEditingController(),
      trailing: Switch(
        value: _isMonthlyInvestment,
        onChanged: (value) => setState(() => _isMonthlyInvestment = value),
      ),
      enabled: false,
      helperText: 'Toggle between lump sum and monthly SIP',
    ),
    if (!_isMonthlyInvestment)
      CalculatorFormField(
        label: 'Lump Sum Investment',
        prefix: '₹',
        controller: _investmentAmountController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter investment amount';
          }
          return null;
        },
        autofocus: true,
        helperText: 'One-time investment amount',
      )
    else
      CalculatorFormField(
        label: 'Monthly SIP Amount',
        prefix: '₹',
        controller: _monthlyInvestmentController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter monthly investment amount';
          }
          return null;
        },
        autofocus: true,
        helperText: 'Monthly investment amount',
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
      label: 'Investment Period',
      suffix: 'Years',
      controller: _investmentPeriodController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter investment period';
        }
        final years = int.tryParse(value) ?? 0;
        if (years < 3) {
          return 'Minimum period is 3 years';
        }
        return null;
      },
      helperText: 'Investment duration (Min: 3 years)',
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
      label: 'Show Tax Benefits',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showTaxBenefits,
        onChanged: (value) => setState(() => _showTaxBenefits = value),
      ),
      enabled: false,
      helperText: 'Calculate tax savings under Section 80C',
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

    final expectedReturn = double.parse(_expectedReturnController.text) / 100;
    final years = int.parse(_investmentPeriodController.text);
    final months = years * 12;
    final monthlyRate = expectedReturn / 12;

    double investedAmount;
    double maturityAmount;

    if (_isMonthlyInvestment) {
      // SIP calculation
      final monthlyInvestment = double.parse(_monthlyInvestmentController.text);
      investedAmount = monthlyInvestment * months;
      maturityAmount =
          monthlyInvestment *
          ((pow(1 + monthlyRate, months) - 1) / monthlyRate) *
          (1 + monthlyRate);
    } else {
      // Lump sum calculation
      investedAmount = double.parse(_investmentAmountController.text);
      maturityAmount = investedAmount * pow(1 + expectedReturn, years);
    }

    final totalReturns = maturityAmount - investedAmount;
    final absoluteReturns = (totalReturns / investedAmount * 100);
    final annualizedReturns =
        (pow(maturityAmount / investedAmount, 1 / years) - 1) * 100;

    // Inflation adjusted calculations
    double? realReturns;
    double? inflationAdjustedValue;
    if (_showInflationImpact) {
      final inflationRate = double.parse(_inflationRateController.text) / 100;
      final realReturnRate =
          ((1 + expectedReturn) / (1 + inflationRate) - 1) * 100;
      realReturns = realReturnRate;
      inflationAdjustedValue = maturityAmount / pow(1 + inflationRate, years);
    }

    // Tax benefit calculations
    double? taxSavings;
    if (_showTaxBenefits && _taxBracketController.text.isNotEmpty) {
      final taxRate = double.parse(_taxBracketController.text) / 100;
      final yearlyInvestment = _isMonthlyInvestment
          ? double.parse(_monthlyInvestmentController.text) * 12
          : double.parse(_investmentAmountController.text);
      final eligibleAmount = min(yearlyInvestment, 150000.0);
      taxSavings = eligibleAmount * taxRate * years;
    }

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Total Investment',
          value: investedAmount,
          highlight: true,
          description: _isMonthlyInvestment
              ? 'Total invested through SIP'
              : 'Lump sum investment',
        ),
        CalculatorResult(
          label: 'Maturity Amount',
          value: maturityAmount,
          highlight: true,
          description: 'Value after $years years',
        ),
        CalculatorResult(
          label: 'Total Returns',
          value: totalReturns,
          description: 'Profit from investment',
        ),
        CalculatorResult(
          label: 'Absolute Returns',
          value: absoluteReturns,
          description: 'Total percentage returns',
          isPercentage: true,
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'XIRR',
          value: annualizedReturns.toDouble(),
          description: 'Annualized returns',
          isPercentage: true,
          isCurrency: false,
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
            label: 'Inflation Adjusted Value',
            value: inflationAdjustedValue!,
            description: 'Today\'s value of maturity amount',
            highlight: true,
          ),
        ],
        if (_showTaxBenefits && taxSavings != null) ...[
          CalculatorResult(
            label: 'Tax Savings',
            value: taxSavings,
            description: 'Total tax benefit under Section 80C',
            highlight: true,
          ),
          CalculatorResult(
            label: 'Net Investment Cost',
            value: investedAmount - taxSavings,
            description: 'Investment amount after tax benefits',
          ),
          CalculatorResult(
            label: 'Effective Returns',
            value: ((maturityAmount / (investedAmount - taxSavings) - 1) * 100),
            description: 'Returns considering tax benefits',
            isPercentage: true,
            isCurrency: false,
          ),
        ],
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
