import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class LifeInsurancePremiumCalculator extends CalculatorScreen {
  const LifeInsurancePremiumCalculator({super.key})
    : super(title: 'Life Insurance Premium Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() =>
      _LifeInsurancePremiumCalculatorState();
}

class _LifeInsurancePremiumCalculatorState
    extends CalculatorScreenState<LifeInsurancePremiumCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _coverAmountController = TextEditingController();
  final _ageController = TextEditingController();
  final _policyTermController = TextEditingController();
  final _annualIncomeController = TextEditingController();
  final _existingCoverController = TextEditingController();
  final _existingPremiumController = TextEditingController();
  final _taxBracketController = TextEditingController();

  bool _isSmoker = false;
  bool _hasHealthIssues = false;
  bool _includeRiders = false;
  bool _showTaxBenefits = false;
  String _policyType = 'Term Insurance';
  String _paymentFrequency = 'Annual';

  final List<String> _policyTypes = [
    'Term Insurance',
    'Endowment Plan',
    'Money Back Policy',
    'Whole Life Plan',
    'ULIP',
  ];

  final List<String> _paymentFrequencies = [
    'Annual',
    'Semi-Annual',
    'Quarterly',
    'Monthly',
  ];

  final Map<String, double> _frequencyLoadings = {
    'Annual': 1.0,
    'Semi-Annual': 0.52,
    'Quarterly': 0.265,
    'Monthly': 0.09,
  };

  List<CalculatorResult>? _results;

  @override
  void dispose() {
    _coverAmountController.dispose();
    _ageController.dispose();
    _policyTermController.dispose();
    _annualIncomeController.dispose();
    _existingCoverController.dispose();
    _existingPremiumController.dispose();
    _taxBracketController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Cover Amount',
      prefix: '₹',
      controller: _coverAmountController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter cover amount';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Sum assured amount',
    ),
    CalculatorFormField(
      label: 'Age',
      controller: _ageController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter age';
        }
        final age = int.tryParse(value) ?? 0;
        if (age < 18) {
          return 'Minimum age is 18 years';
        }
        if (age > 65) {
          return 'Maximum age is 65 years';
        }
        return null;
      },
      helperText: 'Your current age (18-65 years)',
    ),
    CalculatorFormField(
      label: 'Policy Term',
      suffix: 'Years',
      controller: _policyTermController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter policy term';
        }
        return null;
      },
      helperText: 'Duration of policy coverage',
    ),
    CalculatorFormField(
      label: 'Policy Type',
      controller: TextEditingController(),
      suffixWidget: DropdownButton<String>(
        value: _policyType,
        items: _policyTypes
            .map((type) => DropdownMenuItem(value: type, child: Text(type)))
            .toList(),
        onChanged: (value) => setState(() => _policyType = value!),
      ),
      enabled: false,
      helperText: 'Select policy type',
    ),
    CalculatorFormField(
      label: 'Payment Frequency',
      controller: TextEditingController(),
      suffixWidget: DropdownButton<String>(
        value: _paymentFrequency,
        items: _paymentFrequencies
            .map((freq) => DropdownMenuItem(value: freq, child: Text(freq)))
            .toList(),
        onChanged: (value) => setState(() => _paymentFrequency = value!),
      ),
      enabled: false,
      helperText: 'Premium payment frequency',
    ),
    CalculatorFormField(
      label: 'Annual Income',
      prefix: '₹',
      controller: _annualIncomeController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter annual income';
        }
        return null;
      },
      helperText: 'Your yearly income',
    ),
    CalculatorFormField(
      label: 'Smoking Habit',
      controller: TextEditingController(),
      trailing: Switch(
        value: _isSmoker,
        onChanged: (value) => setState(() => _isSmoker = value),
      ),
      enabled: false,
      helperText: 'Are you a smoker?',
    ),
    CalculatorFormField(
      label: 'Health Issues',
      controller: TextEditingController(),
      trailing: Switch(
        value: _hasHealthIssues,
        onChanged: (value) => setState(() => _hasHealthIssues = value),
      ),
      enabled: false,
      helperText: 'Any pre-existing conditions?',
    ),
    CalculatorFormField(
      label: 'Include Riders',
      controller: TextEditingController(),
      trailing: Switch(
        value: _includeRiders,
        onChanged: (value) => setState(() => _includeRiders = value),
      ),
      enabled: false,
      helperText: 'Add critical illness & accidental death benefit',
    ),
    CalculatorFormField(
      label: 'Existing Cover',
      prefix: '₹',
      controller: _existingCoverController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Sum assured of existing policies',
    ),
    CalculatorFormField(
      label: 'Existing Premium',
      prefix: '₹',
      controller: _existingPremiumController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Premium of existing policies',
    ),
    CalculatorFormField(
      label: 'Calculate Tax Benefits',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showTaxBenefits,
        onChanged: (value) => setState(() => _showTaxBenefits = value),
      ),
      enabled: false,
      helperText: 'Show tax benefits under Section 80C',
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

    final coverAmount = double.parse(_coverAmountController.text);
    final age = int.parse(_ageController.text);
    final policyTerm = int.parse(_policyTermController.text);
    final annualIncome = double.parse(_annualIncomeController.text);

    // Base premium calculation (rough estimate)
    double basePremiumRate = 0;
    switch (_policyType) {
      case 'Term Insurance':
        basePremiumRate = 0.0002; // 0.02%
        break;
      case 'Endowment Plan':
        basePremiumRate = 0.08; // 8%
        break;
      case 'Money Back Policy':
        basePremiumRate = 0.1; // 10%
        break;
      case 'Whole Life Plan':
        basePremiumRate = 0.12; // 12%
        break;
      case 'ULIP':
        basePremiumRate = 0.15; // 15%
        break;
    }

    // Adjust base premium rate based on policy term
    basePremiumRate *= (1 + (policyTerm / 100));

    // Age factor (increases with age)
    final ageFactor = 1 + (age - 18) * 0.02;

    // Health and habit loading
    double riskLoading = 1.0;
    if (_isSmoker) riskLoading *= 1.5;
    if (_hasHealthIssues) riskLoading *= 1.3;

    // Calculate annual premium
    double annualPremium =
        coverAmount * basePremiumRate * ageFactor * riskLoading;

    // Add riders if selected
    if (_includeRiders) {
      final ridersPremium = annualPremium * 0.1; // 10% of base premium
      annualPremium += ridersPremium;
    }

    // Calculate frequency-based premium
    final frequencyMultiplier = _frequencyLoadings[_paymentFrequency] ?? 1.0;
    final frequencyPremium = annualPremium * frequencyMultiplier;

    // Calculate tax benefits
    double? taxSavings;
    if (_showTaxBenefits && _taxBracketController.text.isNotEmpty) {
      final taxRate = double.parse(_taxBracketController.text) / 100;
      final eligibleAmount = min(annualPremium, 150000.0); // 80C limit
      taxSavings = eligibleAmount * taxRate;
    }

    // Calculate optimal cover
    double optimalCover = max(
      annualIncome * 10, // 10x annual income
      max(
        coverAmount,
        annualIncome * 20 -
            (double.tryParse(_existingCoverController.text) ?? 0),
      ),
    );

    // Calculate premium to income ratio
    final premiumToIncomeRatio = ((annualPremium / annualIncome) * 100)
        .clamp(0, 100)
        .toDouble();

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Premium Amount',
          value: frequencyPremium,
          highlight: true,
          description: '$_paymentFrequency premium',
        ),
        CalculatorResult(
          label: 'Annual Premium',
          value: annualPremium,
          description: 'Total yearly premium',
        ),
        if (_includeRiders)
          CalculatorResult(
            label: 'Riders Premium',
            value: annualPremium * 0.1,
            description: 'Cost of additional benefits',
          ),
        if (_showTaxBenefits && taxSavings != null) ...[
          CalculatorResult(
            label: 'Tax Benefit',
            value: taxSavings,
            description: 'Annual tax savings',
            highlight: true,
          ),
          CalculatorResult(
            label: 'Net Premium Cost',
            value: annualPremium - taxSavings,
            description: 'Premium after tax benefit',
          ),
        ],
        CalculatorResult(label: 'Cover Analysis', value: 0, isSection: true),
        CalculatorResult(
          label: 'Recommended Cover',
          value: optimalCover,
          description: 'Based on income multiple',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Cover Gap',
          value: max(0, optimalCover - coverAmount),
          description: 'Additional coverage needed',
          highlight: optimalCover > coverAmount,
        ),
        CalculatorResult(label: 'Premium Analysis', value: 0, isSection: true),
        CalculatorResult(
          label: 'Premium to Income Ratio',
          value: premiumToIncomeRatio,
          description: '% of annual income (ideal: <10%)',
          isPercentage: true,
          isCurrency: false,
          highlight: premiumToIncomeRatio > 10,
        ),
        if (_existingPremiumController.text.isNotEmpty)
          CalculatorResult(
            label: 'Total Insurance Cost',
            value:
                annualPremium +
                (double.tryParse(_existingPremiumController.text) ?? 0),
            description: 'Including existing policies',
          ),
        CalculatorResult(label: 'Premium Breakup', value: 0, isSection: true),
        CalculatorResult(
          label: 'Risk Premium',
          value: annualPremium * 0.6,
          description: '60% of premium',
        ),
        CalculatorResult(
          label: 'Investment/Savings',
          value: annualPremium * 0.3,
          description: '30% of premium',
        ),
        CalculatorResult(
          label: 'Administrative Cost',
          value: annualPremium * 0.1,
          description: '10% of premium',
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
