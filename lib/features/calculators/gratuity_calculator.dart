import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class GratuityCalculator extends CalculatorScreen {
  const GratuityCalculator({super.key}) : super(title: 'Gratuity Calculator');

  @override
  State<CalculatorScreen> createState() => _GratuityCalculatorState();
}

class _GratuityCalculatorState
    extends CalculatorScreenState<GratuityCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _basicSalaryController = TextEditingController();
  final _daController = TextEditingController(text: '0');
  final _yearsWorkedController = TextEditingController();
  final _monthsWorkedController = TextEditingController(text: '0');
  final _daysWorkedController = TextEditingController(text: '0');
  final _expectedBasicController = TextEditingController();
  final _expectedDaController = TextEditingController(text: '0');
  final _additionalYearsController = TextEditingController(text: '5');

  String _workType = 'Private'; // or 'Government', or 'PSU'
  bool _isMinimumEligible = false;
  bool _showProjections = false;

  List<CalculatorResult>? _results;

  @override
  void dispose() {
    _basicSalaryController.dispose();
    _daController.dispose();
    _yearsWorkedController.dispose();
    _monthsWorkedController.dispose();
    _daysWorkedController.dispose();
    _expectedBasicController.dispose();
    _expectedDaController.dispose();
    _additionalYearsController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Work Sector',
      controller: TextEditingController(),
      suffixWidget: DropdownButton<String>(
        value: _workType,
        items: ['Private', 'Government', 'PSU']
            .map((type) => DropdownMenuItem(value: type, child: Text(type)))
            .toList(),
        onChanged: (value) => setState(() => _workType = value!),
      ),
      enabled: false,
      helperText: 'Select your work sector',
    ),
    CalculatorFormField(
      label: 'Basic Salary',
      prefix: '₹',
      controller: _basicSalaryController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter basic salary';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Current monthly basic salary',
    ),
    CalculatorFormField(
      label: 'Dearness Allowance',
      prefix: '₹',
      controller: _daController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Monthly DA if applicable',
    ),
    CalculatorFormField(
      label: 'Years of Service',
      controller: _yearsWorkedController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter years worked';
        }
        return null;
      },
      helperText: 'Completed years of service',
    ),
    CalculatorFormField(
      label: 'Additional Months',
      controller: _monthsWorkedController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Additional months worked',
    ),
    CalculatorFormField(
      label: 'Additional Days',
      controller: _daysWorkedController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Additional days worked',
    ),
    CalculatorFormField(
      label: 'Show Future Projections',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showProjections,
        onChanged: (value) => setState(() => _showProjections = value),
      ),
      enabled: false,
      helperText: 'Calculate future gratuity estimates',
    ),
    if (_showProjections) ...[
      CalculatorFormField(
        label: 'Expected Basic',
        prefix: '₹',
        controller: _expectedBasicController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        helperText: 'Expected future basic salary',
      ),
      CalculatorFormField(
        label: 'Expected DA',
        prefix: '₹',
        controller: _expectedDaController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        helperText: 'Expected future DA',
      ),
      CalculatorFormField(
        label: 'Additional Years',
        controller: _additionalYearsController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        helperText: 'Years of future service',
      ),
    ],
  ];

  @override
  void calculate() {
    if (!_formKey.currentState!.validate()) return;

    // Parse input values
    final basicSalary = double.parse(_basicSalaryController.text);
    final da = double.tryParse(_daController.text) ?? 0;
    final yearsWorked = int.parse(_yearsWorkedController.text);
    final monthsWorked = int.tryParse(_monthsWorkedController.text) ?? 0;
    final daysWorked = int.tryParse(_daysWorkedController.text) ?? 0;

    // Calculate total service period
    final totalDays = (yearsWorked * 365) + (monthsWorked * 30) + daysWorked;
    final totalYears = totalDays / 365;
    final roundedYears = (totalDays / 365).floor();
    _isMinimumEligible = totalYears >= 5;

    // Calculate monthly salary for gratuity
    final monthlySalary = basicSalary + da;
    final dailyWage = monthlySalary / 26; // As per Payment of Gratuity Act

    // Calculate gratuity based on sector
    double gratuityAmount = 0;
    switch (_workType) {
      case 'Private':
        // Formula: (15 days * last drawn salary * years of service) / 26
        gratuityAmount = (15 * dailyWage * roundedYears);
        break;
      case 'Government':
        // Formula: (Monthly salary * years of service) / 2
        gratuityAmount = (monthlySalary * roundedYears) / 2;
        break;
      case 'PSU':
        // Formula: (Monthly salary * years of service) / 2
        // Some PSUs might have different formulas
        gratuityAmount = (monthlySalary * roundedYears) / 2;
        break;
    }

    // Calculate future projections if enabled
    double? futureGratuity;
    double? monthlyIncrease;
    double? yearlyIncrease;
    if (_showProjections && _expectedBasicController.text.isNotEmpty) {
      final expectedBasic = double.parse(_expectedBasicController.text);
      final expectedDa = double.tryParse(_expectedDaController.text) ?? 0;
      final additionalYears =
          int.tryParse(_additionalYearsController.text) ?? 5;

      final expectedMonthlySalary = expectedBasic + expectedDa;
      final expectedDailyWage = expectedMonthlySalary / 26;

      switch (_workType) {
        case 'Private':
          futureGratuity =
              (15 * expectedDailyWage * (roundedYears + additionalYears));
          break;
        case 'Government':
        case 'PSU':
          futureGratuity =
              (expectedMonthlySalary * (roundedYears + additionalYears)) / 2;
          break;
      }

      final totalIncrease = futureGratuity! - gratuityAmount;
      yearlyIncrease = totalIncrease / additionalYears;
      monthlyIncrease = yearlyIncrease / 12;
    }

    setState(() {
      _results = [
        CalculatorResult(label: 'Service Period', value: 0, isSection: true),
        CalculatorResult(
          label: 'Total Service',
          value: totalYears,
          description: 'Years of service',
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Eligibility',
          value: _isMinimumEligible ? 1 : 0,
          description: _isMinimumEligible
              ? 'Eligible for gratuity payment'
              : 'Minimum 5 years required',
          highlight: _isMinimumEligible,
          isCurrency: false,
        ),
        CalculatorResult(label: 'Current Gratuity', value: 0, isSection: true),
        CalculatorResult(
          label: 'Monthly Salary',
          value: monthlySalary,
          description: 'Basic + DA considered for gratuity',
        ),
        CalculatorResult(
          label: 'Daily Wage',
          value: dailyWage,
          description: 'Salary ÷ 26 working days',
        ),
        CalculatorResult(
          label: 'Gratuity Amount',
          value: gratuityAmount,
          description: _workType == 'Private'
              ? '15 days × salary × years of service'
              : 'Monthly salary × years ÷ 2',
          highlight: true,
        ),
        if (_showProjections && futureGratuity != null) ...[
          CalculatorResult(
            label: 'Future Projections',
            value: 0,
            isSection: true,
          ),
          CalculatorResult(
            label: 'Future Gratuity',
            value: futureGratuity,
            description: 'Projected gratuity amount',
            highlight: true,
          ),
          CalculatorResult(
            label: 'Total Increase',
            value: futureGratuity - gratuityAmount,
            description: 'Additional gratuity earned',
          ),
          if (yearlyIncrease != null)
            CalculatorResult(
              label: 'Yearly Increase',
              value: yearlyIncrease,
              description: 'Annual gratuity growth',
            ),
          if (monthlyIncrease != null)
            CalculatorResult(
              label: 'Monthly Increase',
              value: monthlyIncrease,
              description: 'Monthly gratuity accrual',
            ),
        ],
        CalculatorResult(label: 'Tax Benefits', value: 0, isSection: true),
        CalculatorResult(
          label: 'Tax Free Amount',
          value: gratuityAmount.clamp(0, 2000000),
          description: 'Maximum ₹20,00,000 tax free',
          highlight: true,
        ),
        if (gratuityAmount > 2000000)
          CalculatorResult(
            label: 'Taxable Amount',
            value: gratuityAmount - 2000000,
            description: 'Amount subject to income tax',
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
