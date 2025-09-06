import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class EducationLoanCalculator extends CalculatorScreen {
  const EducationLoanCalculator({super.key})
    : super(title: 'Education Loan Calculator');

  @override
  State<CalculatorScreen> createState() => _EducationLoanCalculatorState();
}

class _EducationLoanCalculatorState
    extends CalculatorScreenState<EducationLoanCalculator> {
  final _loanAmountController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _tenureController = TextEditingController();
  final _processingFeeController = TextEditingController(text: '1');
  final _courseFeesController = TextEditingController();
  final _livingExpensesController = TextEditingController();
  final _insuranceController = TextEditingController();
  final _moratoriumController = TextEditingController(text: '12');
  final _expectedSalaryController = TextEditingController();

  bool _includeInsurance = false;
  bool _includeLivingExpenses = false;
  bool _showAffordability = false;
  double? _monthlyEMI;

  final Map<String, double> _bankRates = {
    'Bank A': 7.5,
    'Bank B': 8.0,
    'Bank C': 7.8,
    'Bank D': 8.2,
  };

  Map<String, double>? _bankComparison;
  List<CalculatorResult>? _results;

  @override
  void dispose() {
    _loanAmountController.dispose();
    _interestRateController.dispose();
    _tenureController.dispose();
    _processingFeeController.dispose();
    _courseFeesController.dispose();
    _livingExpensesController.dispose();
    _insuranceController.dispose();
    _moratoriumController.dispose();
    _expectedSalaryController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Course Fees',
      prefix: '₹',
      controller: _courseFeesController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter course fees';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Total course/tuition fees',
    ),
    CalculatorFormField(
      label: 'Include Living Expenses',
      controller: TextEditingController(),
      trailing: Switch(
        value: _includeLivingExpenses,
        onChanged: (value) => setState(() => _includeLivingExpenses = value),
      ),
      enabled: false,
      helperText: 'Include accommodation and living costs',
    ),
    if (_includeLivingExpenses)
      CalculatorFormField(
        label: 'Living Expenses',
        prefix: '₹',
        controller: _livingExpensesController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter living expenses';
          }
          return null;
        },
        helperText: 'Monthly living expenses',
      ),
    CalculatorFormField(
      label: 'Interest Rate (p.a.)',
      suffixWidget: Text('%'),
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
      helperText: 'Annual interest rate',
    ),
    CalculatorFormField(
      label: 'Loan Tenure',
      suffix: 'Years',
      controller: _tenureController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter loan tenure';
        }
        final years = int.tryParse(value) ?? 0;
        if (years > 15) {
          return 'Maximum tenure is 15 years';
        }
        return null;
      },
      helperText: 'Duration of loan (Max: 15 years)',
    ),
    CalculatorFormField(
      label: 'Moratorium Period',
      suffix: 'Months',
      controller: _moratoriumController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter moratorium period';
        }
        final months = int.tryParse(value) ?? 0;
        if (months > 24) {
          return 'Maximum moratorium is 24 months';
        }
        return null;
      },
      helperText: 'Interest-only period during study (Max: 24 months)',
    ),
    CalculatorFormField(
      label: 'Processing Fee',
      suffixWidget: Text('%'),
      controller: _processingFeeController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter processing fee percentage';
        }
        return null;
      },
      helperText: 'Processing fee percentage of loan amount',
    ),
    CalculatorFormField(
      label: 'Insurance',
      controller: _insuranceController,
      prefix: '₹',
      trailing: Switch(
        value: _includeInsurance,
        onChanged: (value) => setState(() => _includeInsurance = value),
      ),
      enabled: _includeInsurance,
      helperText: 'Annual insurance premium (optional)',
    ),
    CalculatorFormField(
      label: 'Check Affordability',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showAffordability,
        onChanged: (value) => setState(() => _showAffordability = value),
      ),
      enabled: false,
      helperText: 'Calculate based on expected income',
    ),
    if (_showAffordability)
      CalculatorFormField(
        label: 'Expected Monthly Salary',
        prefix: '₹',
        controller: _expectedSalaryController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter expected salary';
          }
          return null;
        },
        helperText: 'Expected monthly income after course',
      ),
  ];

  @override
  void calculate() {
    if (!_formKey.currentState!.validate()) return;

    final courseFees = double.parse(_courseFeesController.text);
    final livingExpenses = _includeLivingExpenses
        ? (double.tryParse(_livingExpensesController.text) ?? 0)
        : 0.0;
    final interestRate = double.parse(_interestRateController.text);
    final years = int.parse(_tenureController.text);
    final moratoriumMonths = int.parse(_moratoriumController.text);
    final processingFeePercent = double.parse(_processingFeeController.text);

    // Calculate total loan amount
    final monthlyLivingCost = livingExpenses;
    final totalLivingExpenses = monthlyLivingCost * moratoriumMonths;
    final loanAmount = courseFees + totalLivingExpenses;
    _loanAmountController.text = loanAmount.toString();

    final processingFee = loanAmount * processingFeePercent / 100;
    final monthlyRate = interestRate / (12 * 100);
    final totalMonths = years * 12;

    // Calculate interest during moratorium
    final moratoriumInterest = loanAmount * monthlyRate * moratoriumMonths;
    final totalLoanWithMoratorium = loanAmount + moratoriumInterest;

    // Calculate EMI after moratorium
    final emi =
        totalLoanWithMoratorium *
        monthlyRate *
        pow(1 + monthlyRate, totalMonths) /
        (pow(1 + monthlyRate, totalMonths) - 1);
    _monthlyEMI = emi;

    final totalPayment = (emi * totalMonths);
    final totalInterest = totalPayment - loanAmount;

    // Bank comparison calculation
    _bankComparison = {};
    for (var entry in _bankRates.entries) {
      final bankMonthlyRate = entry.value / (12 * 100);
      final bankMoratoriumInterest =
          loanAmount * bankMonthlyRate * moratoriumMonths;
      final bankTotalLoan = loanAmount + bankMoratoriumInterest;
      final bankEmi =
          bankTotalLoan *
          bankMonthlyRate *
          pow(1 + bankMonthlyRate, totalMonths) /
          (pow(1 + bankMonthlyRate, totalMonths) - 1);
      _bankComparison![entry.key] = bankEmi;
    }

    // Calculate insurance cost if included
    double totalInsurance = 0;
    if (_includeInsurance && _insuranceController.text.isNotEmpty) {
      final annualInsurance = double.parse(_insuranceController.text);
      totalInsurance = annualInsurance * years;
    }

    // Calculate affordability
    String? affordabilityMessage;
    if (_showAffordability && _expectedSalaryController.text.isNotEmpty) {
      final expectedSalary = double.parse(_expectedSalaryController.text);
      // EMI should not exceed 40% of salary
      final maxEMI = expectedSalary * 0.4;
      if (emi > maxEMI) {
        affordabilityMessage =
            'Warning: EMI exceeds 40% of expected salary (₹${maxEMI.toInt()})';
      } else {
        final emiToSalaryRatio = (emi / expectedSalary * 100).toStringAsFixed(
          1,
        );
        affordabilityMessage =
            'EMI is $emiToSalaryRatio% of expected salary (recommended: <40%)';
      }
    }

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Total Loan Amount',
          value: loanAmount,
          description: 'Course fees + Living expenses',
          highlight: true,
        ),
        if (_includeLivingExpenses)
          CalculatorResult(
            label: 'Living Expenses',
            value: totalLivingExpenses,
            description: 'Total living expenses during moratorium',
          ),
        CalculatorResult(
          label: 'Interest During Moratorium',
          value: moratoriumInterest,
          description: 'Interest accumulated during study period',
        ),
        CalculatorResult(
          label: 'Loan After Moratorium',
          value: totalLoanWithMoratorium,
          description: 'Principal + Moratorium interest',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Monthly EMI',
          value: emi,
          description: 'EMI after moratorium period',
          highlight: true,
        ),
        if (_showAffordability && affordabilityMessage != null)
          CalculatorResult(
            label: 'Affordability Check',
            value: 0,
            description: affordabilityMessage,
            highlight: true,
          ),
        CalculatorResult(
          label: 'Total Payment',
          value: totalPayment,
          description: 'Total amount you will pay',
        ),
        CalculatorResult(
          label: 'Total Interest',
          value: totalInterest,
          description: 'Total interest payable',
        ),
        CalculatorResult(
          label: 'Processing Fee',
          value: processingFee,
          description: '${processingFeePercent}% of loan amount',
        ),
        if (_includeInsurance)
          CalculatorResult(
            label: 'Total Insurance',
            value: totalInsurance,
            description: 'Insurance premium for $years years',
          ),
        CalculatorResult(
          label: 'Net Amount Disbursed',
          value: loanAmount - processingFee,
          description: 'Loan amount after deducting fees',
          highlight: true,
        ),
        CalculatorResult(
          label: 'APR',
          value: ((totalInterest + processingFee) / (loanAmount * years)) * 100,
          description: 'Annual Percentage Rate',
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
        if (_bankComparison != null && _bankComparison!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bank EMI Comparison',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  ...(_bankComparison!.entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(entry.key),
                          Text(
                            '₹${entry.value.toInt()}',
                            style: TextStyle(
                              color: entry.value < (_monthlyEMI ?? 0)
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )).toList(),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
