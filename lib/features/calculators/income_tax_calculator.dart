import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class IncomeTaxCalculator extends CalculatorScreen {
  const IncomeTaxCalculator({super.key})
    : super(title: 'Income Tax Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _IncomeTaxCalculatorState();
}

class _IncomeTaxCalculatorState
    extends CalculatorScreenState<IncomeTaxCalculator> {
  final _salaryController = TextEditingController();
  final _otherIncomeController = TextEditingController();
  final _section80CController = TextEditingController();
  final _section80DController = TextEditingController();
  final _hraController = TextEditingController();
  final _ltaController = TextEditingController();
  final _npsController = TextEditingController();
  final _homeLoanInterestController = TextEditingController();

  bool _isNewRegime = true; // Default to new regime as per 2024-25
  int _financialYear = 2025; // Current FY

  List<CalculatorResult>? _results;

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Annual Salary Income',
      prefix: '₹',
      controller: _salaryController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter annual salary';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Total salary before deductions',
    ),
    CalculatorFormField(
      label: 'Other Income',
      prefix: '₹',
      controller: _otherIncomeController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Interest, rent, etc. (if any)',
    ),
    if (!_isNewRegime) ...[
      CalculatorFormField(
        label: 'Section 80C Investments',
        prefix: '₹',
        controller: _section80CController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value != null && value.isNotEmpty) {
            final amount = int.parse(value);
            if (amount > 150000) {
              return 'Maximum limit is ₹1,50,000';
            }
          }
          return null;
        },
        helperText: 'PF, ELSS, LIC, etc. (Max: ₹1,50,000)',
      ),
      CalculatorFormField(
        label: 'Health Insurance (80D)',
        prefix: '₹',
        controller: _section80DController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value != null && value.isNotEmpty) {
            final amount = int.parse(value);
            if (amount > 75000) {
              return 'Maximum limit is ₹75,000';
            }
          }
          return null;
        },
        helperText: 'Medical insurance premium (Max: ₹75,000)',
      ),
      CalculatorFormField(
        label: 'HRA Exemption',
        prefix: '₹',
        controller: _hraController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        helperText: 'House Rent Allowance exemption',
      ),
      CalculatorFormField(
        label: 'LTA Exemption',
        prefix: '₹',
        controller: _ltaController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        helperText: 'Leave Travel Allowance exemption',
      ),
      CalculatorFormField(
        label: 'NPS Contribution (80CCD)',
        prefix: '₹',
        controller: _npsController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value != null && value.isNotEmpty) {
            final amount = int.parse(value);
            if (amount > 50000) {
              return 'Additional limit is ₹50,000';
            }
          }
          return null;
        },
        helperText: 'Additional NPS contribution (Max: ₹50,000)',
      ),
      CalculatorFormField(
        label: 'Home Loan Interest',
        prefix: '₹',
        controller: _homeLoanInterestController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value != null && value.isNotEmpty) {
            final amount = int.parse(value);
            if (amount > 200000) {
              return 'Maximum limit is ₹2,00,000';
            }
          }
          return null;
        },
        helperText: 'Interest on home loan (Max: ₹2,00,000)',
      ),
    ],
  ];

  double _calculateTaxNewRegime(double taxableIncome) {
    double tax = 0;

    if (taxableIncome <= 300000) {
      return 0;
    }
    if (taxableIncome <= 600000) {
      tax = (taxableIncome - 300000) * 0.05;
    } else if (taxableIncome <= 900000) {
      tax = 15000 + (taxableIncome - 600000) * 0.10;
    } else if (taxableIncome <= 1200000) {
      tax = 45000 + (taxableIncome - 900000) * 0.15;
    } else if (taxableIncome <= 1500000) {
      tax = 90000 + (taxableIncome - 1200000) * 0.20;
    } else {
      tax = 150000 + (taxableIncome - 1500000) * 0.30;
    }

    return tax;
  }

  double _calculateTaxOldRegime(double taxableIncome) {
    double tax = 0;

    if (taxableIncome <= 250000) {
      return 0;
    }
    if (taxableIncome <= 500000) {
      tax = (taxableIncome - 250000) * 0.05;
    } else if (taxableIncome <= 1000000) {
      tax = 12500 + (taxableIncome - 500000) * 0.20;
    } else {
      tax = 112500 + (taxableIncome - 1000000) * 0.30;
    }

    return tax;
  }

  @override
  void calculate() {
    final salary = double.parse(_salaryController.text);
    final otherIncome = double.tryParse(_otherIncomeController.text) ?? 0;
    double grossIncome = salary + otherIncome;
    double taxableIncome = grossIncome;
    double totalDeductions = 0;

    if (!_isNewRegime) {
      // Calculate deductions for old regime
      final section80C = double.tryParse(_section80CController.text) ?? 0;
      final section80D = double.tryParse(_section80DController.text) ?? 0;
      final hra = double.tryParse(_hraController.text) ?? 0;
      final lta = double.tryParse(_ltaController.text) ?? 0;
      final nps = double.tryParse(_npsController.text) ?? 0;
      final homeLoanInterest =
          double.tryParse(_homeLoanInterestController.text) ?? 0;

      totalDeductions =
          section80C + section80D + hra + lta + nps + homeLoanInterest;
      taxableIncome = grossIncome - totalDeductions;
    }

    // Calculate tax for both regimes
    final taxNewRegime = _calculateTaxNewRegime(grossIncome);
    final taxOldRegime = _calculateTaxOldRegime(taxableIncome);

    // Use tax amount from selected regime
    final taxPayable = _isNewRegime ? taxNewRegime : taxOldRegime;

    // Calculate cess
    final cess = taxPayable * 0.04;
    final totalTaxPayable = taxPayable + cess;

    // Calculate monthly tax liability
    final monthlyTax = totalTaxPayable / 12;

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Total Tax Payable',
          value: totalTaxPayable,
          highlight: true,
          description: 'Annual tax including cess',
        ),
        CalculatorResult(
          label: 'Gross Total Income',
          value: grossIncome,
          description: 'Total income before deductions',
        ),
        CalculatorResult(
          label: 'Total Deductions',
          value: totalDeductions,
          description: 'All applicable deductions',
        ),
        CalculatorResult(
          label: 'Taxable Income',
          value: taxableIncome,
          description: 'Income after deductions',
        ),
        CalculatorResult(
          label: 'Monthly Tax',
          value: monthlyTax,
          description: 'Tax payable per month',
        ),
        CalculatorResult(
          label: 'Health & Education Cess',
          value: cess,
          description: '4% cess on tax amount',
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
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Tax Regime',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    Switch(
                      value: _isNewRegime,
                      onChanged: (value) {
                        setState(() {
                          _isNewRegime = value;
                        });
                      },
                    ),
                    Text(_isNewRegime ? 'New' : 'Old'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Financial Year: ${_financialYear}-${(_financialYear + 1).toString().substring(2)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        CalculatorResultsCard(results: _results!),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tax Saving Tips',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text('• Invest in tax-saving instruments under 80C'),
                const Text('• Get health insurance for tax benefits under 80D'),
                const Text('• Consider NPS for additional tax benefits'),
                const Text('• Claim HRA if living in rented accommodation'),
                const Text('• Submit investment proofs on time'),
                const Text('• Keep all tax-related documents organized'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
