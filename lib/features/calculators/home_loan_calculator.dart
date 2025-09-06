import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class HomeLoanCalculator extends CalculatorScreen {
  const HomeLoanCalculator({super.key}) : super(title: 'Home Loan Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _HomeLoanCalculatorState();
}

class _HomeLoanCalculatorState
    extends CalculatorScreenState<HomeLoanCalculator> {
  final _propertyValueController = TextEditingController();
  final _downPaymentController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _tenureController = TextEditingController();
  final _processingFeeController = TextEditingController(text: '1');
  final _stampDutyController = TextEditingController(text: '5');
  final _registrationController = TextEditingController(text: '1');
  final _insuranceController = TextEditingController();
  final _maintenanceController = TextEditingController();
  final _propertyTaxController = TextEditingController(text: '2');

  bool _includeInsurance = false;
  bool _includeMaintenance = false;
  bool _showTaxBenefits = false;
  int _selectedYear = 1;

  final List<String> _propertyTypes = [
    'Apartment',
    'Independent House',
    'Villa',
    'Plot + Construction',
  ];
  String _selectedPropertyType = 'Apartment';

  List<CalculatorResult>? _results;
  List<Map<String, dynamic>>? _yearlyBreakdown;

  @override
  void dispose() {
    _propertyValueController.dispose();
    _downPaymentController.dispose();
    _interestRateController.dispose();
    _tenureController.dispose();
    _processingFeeController.dispose();
    _stampDutyController.dispose();
    _registrationController.dispose();
    _insuranceController.dispose();
    _maintenanceController.dispose();
    _propertyTaxController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Property Type',
      controller: TextEditingController(),
      suffixWidget: DropdownButton<String>(
        value: _selectedPropertyType,
        items: _propertyTypes
            .map((type) => DropdownMenuItem(value: type, child: Text(type)))
            .toList(),
        onChanged: (value) => setState(() => _selectedPropertyType = value!),
      ),
      helperText: 'Select your property type',
    ),
    CalculatorFormField(
      label: 'Property Value',
      prefix: '₹',
      controller: _propertyValueController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter property value';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Total property cost',
    ),
    CalculatorFormField(
      label: 'Down Payment',
      prefix: '₹',
      controller: _downPaymentController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter down payment amount';
        }
        final downPayment = int.tryParse(value) ?? 0;
        final propertyValue = int.tryParse(_propertyValueController.text) ?? 0;
        if (downPayment < (propertyValue * 0.20)) {
          return 'Minimum 20% down payment required';
        }
        if (downPayment >= propertyValue) {
          return 'Down payment cannot exceed property value';
        }
        return null;
      },
      helperText: 'Minimum 20% of property value',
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
        if (years > 30) {
          return 'Maximum tenure is 30 years';
        }
        return null;
      },
      helperText: 'Duration of loan (Max: 30 years)',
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
      label: 'Stamp Duty',
      suffix: '%',
      controller: _stampDutyController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter stamp duty percentage';
        }
        return null;
      },
      helperText: 'Stamp duty percentage',
    ),
    CalculatorFormField(
      label: 'Registration Charges',
      suffix: '%',
      controller: _registrationController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter registration charges';
        }
        return null;
      },
      helperText: 'Registration fee percentage',
    ),
    CalculatorFormField(
      label: 'Property Tax (p.a.)',
      suffix: '%',
      controller: _propertyTaxController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter property tax percentage';
        }
        return null;
      },
      helperText: 'Annual property tax percentage',
    ),
    CalculatorFormField(
      label: 'Home Insurance',
      prefix: '₹',
      controller: _insuranceController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      enabled: _includeInsurance,
      validator: (value) {
        if (_includeInsurance && (value == null || value.isEmpty)) {
          return 'Please enter insurance premium';
        }
        return null;
      },
      helperText: 'Annual home insurance premium',
      suffixWidget: Switch(
        value: _includeInsurance,
        onChanged: (value) => setState(() => _includeInsurance = value),
      ),
    ),
    CalculatorFormField(
      label: 'Maintenance Charges',
      prefix: '₹',
      controller: _maintenanceController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      enabled: _includeMaintenance,
      validator: (value) {
        if (_includeMaintenance && (value == null || value.isEmpty)) {
          return 'Please enter monthly maintenance';
        }
        return null;
      },
      helperText: 'Monthly maintenance charges',
      suffixWidget: Switch(
        value: _includeMaintenance,
        onChanged: (value) => setState(() => _includeMaintenance = value),
      ),
    ),
  ];

  @override
  void calculate() {
    final propertyValue = double.parse(_propertyValueController.text);
    final downPayment = double.parse(_downPaymentController.text);
    final interestRate = double.parse(_interestRateController.text);
    final years = int.parse(_tenureController.text);
    final processingFeePercent = double.parse(_processingFeeController.text);
    final stampDutyPercent = double.parse(_stampDutyController.text);
    final registrationPercent = double.parse(_registrationController.text);
    final propertyTaxPercent = double.parse(_propertyTaxController.text);

    final loanAmount = propertyValue - downPayment;
    final processingFee = loanAmount * processingFeePercent / 100;
    final stampDuty = propertyValue * stampDutyPercent / 100;
    final registrationFee = propertyValue * registrationPercent / 100;
    final annualPropertyTax = propertyValue * propertyTaxPercent / 100;

    final monthlyRate = interestRate / (12 * 100);
    final months = years * 12;

    // Calculate EMI using formula: P * r * (1+r)^n / ((1+r)^n - 1)
    final emi =
        loanAmount *
        monthlyRate *
        pow(1 + monthlyRate, months) /
        (pow(1 + monthlyRate, months) - 1);

    final totalPayment = emi * months;
    final totalInterest = totalPayment - loanAmount;

    // Additional costs
    double monthlyMaintenance = 0;
    if (_includeMaintenance && _maintenanceController.text.isNotEmpty) {
      monthlyMaintenance = double.parse(_maintenanceController.text);
    }

    double annualInsurance = 0;
    if (_includeInsurance && _insuranceController.text.isNotEmpty) {
      annualInsurance = double.parse(_insuranceController.text);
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
        'propertyTax': annualPropertyTax,
        'insurance': annualInsurance,
        'maintenance': monthlyMaintenance * 12,
        'remainingLoan': remainingLoan,
        'totalPaid': totalPaidSoFar,
      });
    }

    // Tax benefits calculation
    double taxSavings = 0;
    if (_showTaxBenefits) {
      // Principal deduction under 80C (max 1.5L)
      final yearlyPrincipal = min(150000.0, loanAmount / years);
      // Interest deduction under 24(b) (max 2L)
      final yearlyInterest = min(200000.0, totalInterest / years);

      final taxRate = 0.3; // Assuming highest tax bracket
      taxSavings = (yearlyPrincipal + yearlyInterest) * taxRate * years;
    }

    final totalMonthlyPayment =
        emi +
        (annualPropertyTax / 12) +
        (annualInsurance / 12) +
        monthlyMaintenance;

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Monthly EMI',
          value: emi,
          highlight: true,
          description: 'Monthly loan installment',
        ),
        CalculatorResult(
          label: 'Total Monthly Payment',
          value: totalMonthlyPayment,
          highlight: true,
          description: 'EMI + Tax + Insurance + Maintenance',
        ),
        CalculatorResult(
          label: 'Loan Details',
          value: 0,
          description: 'Loan amount and charges',
        ),
        CalculatorResult(
          label: 'Loan Amount',
          value: loanAmount,
          description: 'Principal loan amount',
        ),
        CalculatorResult(
          label: 'Down Payment',
          value: downPayment,
          description:
              '${((downPayment / propertyValue) * 100).toStringAsFixed(1)}% of property value',
        ),
        CalculatorResult(
          label: 'Total Interest',
          value: totalInterest,
          description: 'Total interest payable',
        ),
        CalculatorResult(
          label: 'One-time Charges',
          value: 0,
          description: 'Initial payment details',
        ),
        CalculatorResult(
          label: 'Processing Fee',
          value: processingFee,
          description: '${processingFeePercent}% of loan amount',
        ),
        CalculatorResult(
          label: 'Stamp Duty',
          value: stampDuty,
          description: '${stampDutyPercent}% of property value',
        ),
        CalculatorResult(
          label: 'Registration Charges',
          value: registrationFee,
          description: '${registrationPercent}% of property value',
        ),
        CalculatorResult(
          label: 'Total Initial Payment',
          value: downPayment + processingFee + stampDuty + registrationFee,
          highlight: true,
          description: 'Down payment + All charges',
        ),
        CalculatorResult(
          label: 'Recurring Charges',
          value: 0,
          description: 'Annual recurring expenses',
        ),
        CalculatorResult(
          label: 'Property Tax (Annual)',
          value: annualPropertyTax,
          description: '${propertyTaxPercent}% of property value',
        ),
        if (_includeInsurance)
          CalculatorResult(
            label: 'Insurance (Annual)',
            value: annualInsurance,
            description: 'Annual insurance premium',
          ),
        if (_includeMaintenance)
          CalculatorResult(
            label: 'Maintenance (Annual)',
            value: monthlyMaintenance * 12,
            description: 'Annual maintenance charges',
          ),
        CalculatorResult(
          label: 'Total Cost Analysis',
          value: 0,
          description: 'Complete cost breakdown',
        ),
        CalculatorResult(
          label: 'Property Value',
          value: propertyValue,
          description: 'Total property cost',
        ),
        CalculatorResult(
          label: 'Total Interest',
          value: totalInterest,
          description: 'Total interest over ${years} years',
        ),
        CalculatorResult(
          label: 'Total Charges',
          value: processingFee + stampDuty + registrationFee,
          description: 'All one-time charges',
        ),
        CalculatorResult(
          label: 'Total Recurring Cost',
          value:
              (annualPropertyTax +
                  annualInsurance +
                  (monthlyMaintenance * 12)) *
              years,
          description: 'All recurring costs over ${years} years',
        ),
        if (_showTaxBenefits)
          CalculatorResult(
            label: 'Tax Benefits',
            value: taxSavings,
            highlight: true,
            description: 'Total tax savings over ${years} years',
          ),
        CalculatorResult(
          label: 'Total Cost of Ownership',
          value:
              propertyValue +
              totalInterest +
              processingFee +
              stampDuty +
              registrationFee +
              (annualPropertyTax * years) +
              (annualInsurance * years) +
              (monthlyMaintenance * 12 * years) -
              (_showTaxBenefits ? taxSavings : 0),
          highlight: true,
          description: 'Total cost including all charges',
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
        if (_yearlyBreakdown != null) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Year-wise Breakdown',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  const SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Text(
                      'Swipe to see yearly details →',
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _yearlyBreakdown!.length,
                      itemBuilder: (context, index) {
                        final year = _yearlyBreakdown![index];
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedYear = index + 1),
                          child: Card(
                            elevation: 2,
                            color: _selectedYear == index + 1
                                ? Theme.of(context).colorScheme.primaryContainer
                                : null,
                            margin: const EdgeInsets.all(4),
                            child: Container(
                              width: 180,
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Year ${year['year']}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall,
                                  ),
                                  const Divider(),
                                  Text(
                                    'Principal: ₹${year['principal'].toInt()}',
                                  ),
                                  Text(
                                    'Interest: ₹${year['interest'].toInt()}',
                                  ),
                                  Text(
                                    'Property Tax: ₹${year['propertyTax'].toInt()}',
                                  ),
                                  if (_includeInsurance)
                                    Text(
                                      'Insurance: ₹${year['insurance'].toInt()}',
                                    ),
                                  if (_includeMaintenance)
                                    Text(
                                      'Maintenance: ₹${year['maintenance'].toInt()}',
                                    ),
                                  Text(
                                    'Balance: ₹${year['remainingLoan'].toInt()}',
                                  ),
                                  const Divider(),
                                  Text(
                                    'Total Paid: ₹${year['totalPaid'].toInt()}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Home Loan Tips',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Loan Strategy:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text('• Higher down payment reduces EMI burden'),
                const Text('• Compare interest rates across banks'),
                const Text('• Check for pre-payment penalties'),
                const Text('• Consider floating vs fixed rates'),
                const SizedBox(height: 8),
                const Text(
                  'Tax Benefits:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text('• Principal repayment under Section 80C'),
                const Text('• Interest deduction under Section 24(b)'),
                const Text('• Additional benefits for first-time buyers'),
                const SizedBox(height: 8),
                const Text(
                  'Property Costs:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text('• Factor in registration and stamp duty'),
                const Text('• Consider future maintenance costs'),
                const Text('• Budget for property tax increases'),
                const Text('• Include insurance in planning'),
                const SizedBox(height: 8),
                const Text(
                  'Long-term Planning:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text('• Keep emergency fund for EMIs'),
                const Text('• Plan for property appreciation'),
                const Text('• Consider location growth potential'),
                const Text('• Review refinancing options periodically'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
