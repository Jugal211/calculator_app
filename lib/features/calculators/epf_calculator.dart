import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class EPFCalculator extends CalculatorScreen {
  const EPFCalculator({super.key}) : super(title: 'EPF Calculator');

  @override
  State<CalculatorScreen> createState() => _EPFCalculatorState();
}

class _EPFCalculatorState extends CalculatorScreenState<EPFCalculator> {
  final _basicSalaryController = TextEditingController();
  final _currentEPFBalanceController = TextEditingController();
  final _interestRateController = TextEditingController(
    text: '8.15',
  ); // Current EPF rate
  final _tenureController = TextEditingController();
  final _employeeContributionController = TextEditingController(
    text: '12',
  ); // Default 12%
  final _employerContributionController = TextEditingController(
    text: '12',
  ); // Default 12%

  List<CalculatorResult>? _results;

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Monthly Basic Salary',
      prefix: '₹',
      controller: _basicSalaryController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your monthly basic salary';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Your monthly basic salary + DA',
    ),
    CalculatorFormField(
      label: 'Current EPF Balance',
      prefix: '₹',
      controller: _currentEPFBalanceController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter current EPF balance (0 if new)';
        }
        return null;
      },
      helperText: 'Your existing EPF balance (0 if starting new)',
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
          return 'Please enter the interest rate';
        }
        return null;
      },
      helperText: 'Current EPF interest rate is 8.15%',
    ),
    CalculatorFormField(
      label: 'Time Period',
      suffix: 'Years',
      controller: _tenureController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the time period';
        }
        return null;
      },
      helperText: 'Expected service period in years',
    ),
    CalculatorFormField(
      label: 'Employee Contribution',
      suffix: '%',
      controller: _employeeContributionController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter employee contribution %';
        }
        return null;
      },
      helperText: 'Usually 12% of basic salary',
    ),
    CalculatorFormField(
      label: 'Employer Contribution',
      suffix: '%',
      controller: _employerContributionController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter employer contribution %';
        }
        return null;
      },
      helperText: 'Usually 12% of basic salary',
    ),
  ];

  @override
  void calculate() {
    final basicSalary = double.parse(_basicSalaryController.text);
    final currentBalance = double.parse(_currentEPFBalanceController.text);
    final ratePerAnnum = double.parse(_interestRateController.text);
    final tenure = int.parse(_tenureController.text);
    final employeeContribution = double.parse(
      _employeeContributionController.text,
    );
    final employerContribution = double.parse(
      _employerContributionController.text,
    );

    final monthlyEmployeeContribution =
        (basicSalary * employeeContribution) / 100;
    final monthlyEmployerContribution =
        (basicSalary * employerContribution) / 100;
    final totalMonthlyContribution =
        monthlyEmployeeContribution + monthlyEmployerContribution;

    final monthlyRate = ratePerAnnum / (12 * 100);
    double balance = currentBalance;

    // Calculate year by year, considering monthly contributions
    for (int year = 1; year <= tenure; year++) {
      for (int month = 1; month <= 12; month++) {
        // Add monthly contribution
        balance += totalMonthlyContribution;
        // Add monthly interest
        balance += balance * monthlyRate;
      }
    }

    final totalContribution =
        (totalMonthlyContribution * 12 * tenure) + currentBalance;
    final totalInterest = balance - totalContribution;
    final employeeTotal = monthlyEmployeeContribution * 12 * tenure;
    final employerTotal = monthlyEmployerContribution * 12 * tenure;

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Total EPF Balance',
          value: balance,
          highlight: true,
          description: 'Estimated corpus after ${tenure} years',
        ),
        CalculatorResult(
          label: 'Total Contribution',
          value: totalContribution,
          description: 'Your total investment including current balance',
        ),
        CalculatorResult(
          label: 'Total Interest Earned',
          value: totalInterest,
          description: 'Interest earned over ${tenure} years',
        ),
        CalculatorResult(
          label: 'Your Contribution',
          value: employeeTotal,
          description: 'Total amount you contributed',
        ),
        CalculatorResult(
          label: 'Employer Contribution',
          value: employerTotal,
          description: 'Total amount employer contributed',
        ),
        CalculatorResult(
          label: 'Monthly Contribution',
          value: totalMonthlyContribution,
          description: 'Total monthly deposit (You + Employer)',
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
