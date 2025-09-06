import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class APYCalculator extends CalculatorScreen {
  const APYCalculator({super.key}) : super(title: 'APY Calculator');

  @override
  State<CalculatorScreen> createState() => _APYCalculatorState();
}

class _APYCalculatorState extends CalculatorScreenState<APYCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  final _monthlyContributionController = TextEditingController();

  String _targetPension = '1000';
  bool _showContributionForAllPensions = false;

  final List<String> _pensionOptions = ['1000', '2000', '3000', '4000', '5000'];

  List<CalculatorResult>? _results;

  @override
  void dispose() {
    _ageController.dispose();
    _monthlyContributionController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Current Age',
      controller: _ageController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your age';
        }
        final age = int.tryParse(value) ?? 0;
        if (age < 18) {
          return 'Minimum age is 18 years';
        }
        if (age > 40) {
          return 'Maximum age is 40 years';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Your current age (18-40 years)',
    ),
    CalculatorFormField(
      label: 'Target Monthly Pension',
      controller: TextEditingController(),
      suffixWidget: DropdownButton<String>(
        value: _targetPension,
        items: _pensionOptions
            .map(
              (pension) =>
                  DropdownMenuItem(value: pension, child: Text('₹$pension')),
            )
            .toList(),
        onChanged: (value) {
          setState(() {
            _targetPension = value!;
            _calculateContribution();
          });
        },
      ),
      enabled: false,
      helperText: 'Pension amount after 60 years',
    ),
    CalculatorFormField(
      label: 'Monthly Contribution',
      prefix: '₹',
      controller: _monthlyContributionController,
      enabled: false, // This is calculated based on age and target pension
      helperText: 'Required monthly contribution',
    ),
    CalculatorFormField(
      label: 'Show All Pension Options',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showContributionForAllPensions,
        onChanged: (value) => setState(() {
          _showContributionForAllPensions = value;
          calculate();
        }),
      ),
      enabled: false,
      helperText: 'View details for all pension amounts',
    ),
  ];

  void _calculateContribution() {
    if (_ageController.text.isEmpty) return;

    final age = int.parse(_ageController.text);
    final targetPension = int.parse(_targetPension);
    final contribution = _getMonthlyContribution(age, targetPension);
    _monthlyContributionController.text = contribution.toString();
  }

  int _getMonthlyContribution(int age, int pension) {
    // These are approximate values. Actual values should be updated as per latest APY guidelines
    final Map<int, Map<int, int>> contributionChart = {
      1000: {18: 42, 20: 50, 25: 76, 30: 116, 35: 181, 40: 291},
      2000: {18: 84, 20: 100, 25: 151, 30: 231, 35: 362, 40: 582},
      3000: {18: 126, 20: 150, 25: 226, 30: 347, 35: 543, 40: 873},
      4000: {18: 168, 20: 198, 25: 301, 30: 462, 35: 722, 40: 1164},
      5000: {18: 210, 20: 248, 25: 376, 30: 577, 35: 902, 40: 1454},
    };

    final ageRanges = [18, 20, 25, 30, 35, 40];
    int nearestAge = 40;

    for (final rangeAge in ageRanges) {
      if (age <= rangeAge) {
        nearestAge = rangeAge;
        break;
      }
    }

    return contributionChart[pension]![nearestAge] ?? 0;
  }

  @override
  void calculate() {
    if (!_formKey.currentState!.validate()) return;

    final age = int.parse(_ageController.text);
    final years = 60 - age;
    final currentPension = int.parse(_targetPension);
    final monthlyContribution = _getMonthlyContribution(age, currentPension);
    final totalContribution = monthlyContribution * 12 * years;
    final totalPension = currentPension * 12;
    final spousePension = currentPension * 0.5; // 50% for spouse
    final returnOnInvestment = _calculateRoI(
      totalContribution,
      totalPension,
      years,
    );

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Selected Pension Plan',
          value: 0,
          isSection: true,
        ),
        CalculatorResult(
          label: 'Monthly Contribution',
          value: monthlyContribution.toDouble(),
          description: 'Required monthly investment',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Investment Period',
          value: years.toDouble(),
          description: 'Years till age 60',
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Total Investment',
          value: totalContribution.toDouble(),
          description: 'Total amount invested',
          highlight: true,
        ),
        CalculatorResult(label: 'Pension Benefits', value: 0, isSection: true),
        CalculatorResult(
          label: 'Monthly Pension',
          value: currentPension.toDouble(),
          description: 'Pension after 60 years',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Yearly Pension',
          value: totalPension.toDouble(),
          description: 'Annual pension amount',
        ),
        CalculatorResult(
          label: 'Spouse Pension',
          value: spousePension,
          description: '50% of monthly pension',
        ),
        CalculatorResult(label: 'Return Analysis', value: 0, isSection: true),
        CalculatorResult(
          label: 'Estimated Returns',
          value: returnOnInvestment,
          description: 'Approximate IRR',
          isPercentage: true,
          isCurrency: false,
          highlight: true,
        ),
        CalculatorResult(
          label: 'Break-even Age',
          value: _calculateBreakEvenAge(totalContribution, currentPension),
          description: 'Years to recover investment',
          isCurrency: false,
        ),
        if (_showContributionForAllPensions) ...[
          CalculatorResult(
            label: 'Other Pension Options',
            value: 0,
            isSection: true,
          ),
          ..._pensionOptions.where((p) => p != _targetPension).map((pension) {
            final amount = int.parse(pension);
            final contribution = _getMonthlyContribution(age, amount);
            return CalculatorResult(
              label: '₹$pension Pension Plan',
              value: contribution.toDouble(),
              description: 'Monthly contribution needed',
            );
          }).toList(),
        ],
        CalculatorResult(label: 'Important Notes', value: 0, isSection: true),
        CalculatorResult(
          label: 'Minimum Investment',
          value: years * 12,
          description: 'Minimum months of contribution',
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Guaranteed Period',
          value: 20,
          description: 'Years of guaranteed pension',
          isCurrency: false,
        ),
      ];
    });
  }

  double _calculateRoI(int totalInvestment, int yearlyPension, int years) {
    // This is a simplified IRR calculation
    // For actual returns, consider mortality tables and exact cash flows
    final investmentYears = years.toDouble();
    final pensionYears = 20.0; // Assuming 20 years of pension

    // Using a simple IRR approximation
    final ratio = yearlyPension / totalInvestment;
    return ((ratio * pensionYears / investmentYears) - 1) * 100;
  }

  double _calculateBreakEvenAge(int totalInvestment, int monthlyPension) {
    final yearlyPension = monthlyPension * 12;
    return (totalInvestment / yearlyPension) + 60;
  }

  @override
  Widget buildResults() {
    if (_results == null) {
      return const SizedBox.shrink();
    }

    return CalculatorResultsCard(results: _results!);
  }
}
