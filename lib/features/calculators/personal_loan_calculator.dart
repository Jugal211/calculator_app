import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class PersonalLoanCalculator extends CalculatorScreen {
  const PersonalLoanCalculator({super.key})
    : super(title: 'Personal Loan Calculator');

  @override
  State<CalculatorScreen> createState() => _PersonalLoanCalculatorState();
}

class _PersonalLoanCalculatorState
    extends CalculatorScreenState<PersonalLoanCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _loanAmountController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _tenureController = TextEditingController();
  final _processingFeeController = TextEditingController(text: '2');
  final _annualIncomeController = TextEditingController();
  final _existingEmiController = TextEditingController();
  final _creditScoreController = TextEditingController();

  bool _showEligibility = false;
  double? _monthlyEMI;

  final Map<String, double> _bankRates = {
    'Bank A': 10.5,
    'Bank B': 11.2,
    'Bank C': 10.8,
    'Bank D': 11.5,
  };

  Map<String, double>? _bankComparison;
  List<CalculatorResult>? _results;
  List<Map<String, dynamic>>? _yearlyBreakdown;

  @override
  void dispose() {
    _loanAmountController.dispose();
    _interestRateController.dispose();
    _tenureController.dispose();
    _processingFeeController.dispose();
    _annualIncomeController.dispose();
    _existingEmiController.dispose();
    _creditScoreController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Loan Amount',
      prefix: '₹',
      controller: _loanAmountController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter loan amount';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Amount you want to borrow',
    ),
    CalculatorFormField(
      label: 'Interest Rate (p.a.)',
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
        if (years > 5) {
          return 'Maximum tenure is 5 years';
        }
        return null;
      },
      helperText: 'Duration of loan (Max: 5 years)',
    ),
    CalculatorFormField(
      label: 'Processing Fee',
      suffix: '%',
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
      label: 'Check Eligibility',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showEligibility,
        onChanged: (value) => setState(() => _showEligibility = value),
      ),
      enabled: false,
      helperText: 'Toggle eligibility check',
    ),
    if (_showEligibility) ...[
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
        label: 'Existing EMIs',
        prefix: '₹',
        controller: _existingEmiController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        helperText: 'Total of your current EMIs (if any)',
      ),
      CalculatorFormField(
        label: 'Credit Score',
        controller: _creditScoreController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value != null && value.isNotEmpty) {
            final score = int.tryParse(value) ?? 0;
            if (score < 300 || score > 900) {
              return 'Score must be between 300 and 900';
            }
          }
          return null;
        },
        helperText: 'Your CIBIL score (optional)',
      ),
    ],
  ];

  @override
  void calculate() {
    if (!_formKey.currentState!.validate()) return;

    final loanAmount = double.parse(_loanAmountController.text);
    final interestRate = double.parse(_interestRateController.text);
    final years = int.parse(_tenureController.text);
    final processingFeePercent = double.parse(_processingFeeController.text);

    final processingFee = loanAmount * processingFeePercent / 100;
    final monthlyRate = interestRate / (12 * 100);
    final months = years * 12;

    // Calculate EMI
    final emi =
        loanAmount *
        monthlyRate *
        pow(1 + monthlyRate, months) /
        (pow(1 + monthlyRate, months) - 1);
    _monthlyEMI = emi;

    final totalPayment = emi * months;
    final totalInterest = totalPayment - loanAmount;

    // Bank comparison calculation
    _bankComparison = {};
    for (var entry in _bankRates.entries) {
      final bankMonthlyRate = entry.value / (12 * 100);
      final bankEmi =
          loanAmount *
          bankMonthlyRate *
          pow(1 + bankMonthlyRate, months) /
          (pow(1 + bankMonthlyRate, months) - 1);
      _bankComparison![entry.key] = bankEmi;
    }

    // Calculate eligibility
    double? eligibleAmount;
    String? eligibilityMessage;
    if (_showEligibility && _annualIncomeController.text.isNotEmpty) {
      final annualIncome = double.parse(_annualIncomeController.text);
      final monthlyIncome = annualIncome / 12;
      final existingEMIs = _existingEmiController.text.isEmpty
          ? 0.0
          : double.tryParse(_existingEmiController.text) ?? 0.0;
      final creditScore = _creditScoreController.text.isEmpty
          ? 750
          : int.tryParse(_creditScoreController.text) ?? 750;

      // Max EMI allowed is 50% of monthly income
      final maxEMI = (monthlyIncome * 0.5) - existingEMIs;
      if (maxEMI <= 0) {
        eligibilityMessage = 'Not eligible due to high existing EMIs';
      } else {
        // Calculate maximum eligible loan amount
        eligibleAmount =
            maxEMI *
            (pow(1 + monthlyRate, months) - 1) /
            (monthlyRate * pow(1 + monthlyRate, months));

        // Adjust based on credit score
        if (creditScore < 650) {
          eligibleAmount *= 0.6; // 60% of calculated amount
        } else if (creditScore < 750) {
          eligibleAmount *= 0.8; // 80% of calculated amount
        }

        if (eligibleAmount < loanAmount) {
          eligibilityMessage =
              'You are eligible for a loan up to ₹${eligibleAmount.toInt()}';
        } else {
          eligibilityMessage = 'You are eligible for the requested loan amount';
        }
      }
    }

    // Calculate year-wise breakup
    _yearlyBreakdown = [];
    double remainingLoan = loanAmount;
    double totalPaidSoFar = 0;

    for (int year = 1; year <= years; year++) {
      double yearlyPrincipal = 0;
      double yearlyInterest = 0;

      for (int month = 1; month <= 12; month++) {
        final monthlyInterest = remainingLoan * monthlyRate;
        final monthlyPrincipal = emi - monthlyInterest;

        yearlyPrincipal += monthlyPrincipal;
        yearlyInterest += monthlyInterest;
        remainingLoan -= monthlyPrincipal;
        totalPaidSoFar += emi;
      }

      _yearlyBreakdown!.add({
        'year': year,
        'principal': yearlyPrincipal,
        'interest': yearlyInterest,
        'remainingLoan': remainingLoan,
        'totalPaid': totalPaidSoFar,
      });
    }

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Monthly EMI',
          value: emi,
          highlight: true,
          description: 'Monthly installment amount',
        ),
        if (_showEligibility && eligibilityMessage != null) ...[
          CalculatorResult(
            label: 'Eligibility',
            value: eligibleAmount ?? 0,
            description: eligibilityMessage,
            highlight: true,
          ),
        ],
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
        CalculatorResult(
          label: 'APR',
          value: ((totalInterest + processingFee) / (loanAmount * years)) * 100,
          description: 'Annual Percentage Rate',
        ),
        CalculatorResult(
          label: 'Net Amount Disbursed',
          value: loanAmount - processingFee,
          description: 'Loan amount after deducting fees',
          highlight: true,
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
        if (_yearlyBreakdown != null && _yearlyBreakdown!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Year-wise Breakup',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  ...(_yearlyBreakdown!.map(
                    (year) => ExpansionTile(
                      title: Text('Year ${year['year']}'),
                      children: [
                        ListTile(
                          title: const Text('Principal Paid'),
                          trailing: Text(
                            '₹${year['principal'].toStringAsFixed(0)}',
                          ),
                        ),
                        ListTile(
                          title: const Text('Interest Paid'),
                          trailing: Text(
                            '₹${year['interest'].toStringAsFixed(0)}',
                          ),
                        ),
                        ListTile(
                          title: const Text('Remaining Loan'),
                          trailing: Text(
                            '₹${year['remainingLoan'].toStringAsFixed(0)}',
                          ),
                        ),
                        ListTile(
                          title: const Text('Total Paid'),
                          trailing: Text(
                            '₹${year['totalPaid'].toStringAsFixed(0)}',
                          ),
                        ),
                      ],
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
