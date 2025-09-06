import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class CarLoanCalculator extends CalculatorScreen {
  const CarLoanCalculator({super.key})
    : super(title: 'Car Loan EMI Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _CarLoanCalculatorState();
}

class _CarLoanCalculatorState extends CalculatorScreenState<CarLoanCalculator> {
  double? _monthlyEMI;
  final _carPriceController = TextEditingController();
  final _downPaymentController = TextEditingController();
  final _interestRateController = TextEditingController();
  final _tenureController = TextEditingController();
  final _processingFeeController = TextEditingController(text: '1');
  final _insuranceController = TextEditingController();
  final _foreclosureChargeController = TextEditingController(text: '5');
  final _resaleValueController = TextEditingController(text: '50');
  final _monthlyMaintenanceController = TextEditingController();
  final _annualMileageController = TextEditingController();
  final _fuelEfficiencyController = TextEditingController();
  final _fuelPriceController = TextEditingController();
  final _monthlyLeaseController = TextEditingController();
  final _leaseDownPaymentController = TextEditingController();
  final _investmentReturnController = TextEditingController(text: '12');
  final _taxBracketController = TextEditingController();

  // Eco savings
  final Map<String, double> _ecoSavings = {
    'fuelSavings': 0,
    'taxBenefits': 0,
    'maintenanceSavings': 0,
    'carbonCredits': 0,
  };

  bool _includeInsurance = false;
  bool _includeMaintenance = false;
  bool _showLeaseComparison = false;
  bool _showInvestmentComparison = false;
  bool _showTaxBenefits = false;
  bool _isEcoFriendly = false;
  int _selectedYear = 1;

  final Map<String, double> _bankRates = {
    'Bank A': 8.5,
    'Bank B': 8.9,
    'Bank C': 9.2,
    'Bank D': 8.7,
  };

  List<CalculatorResult>? _results;
  List<Map<String, dynamic>>? _yearlyBreakdown;
  Map<String, double>? _bankComparison;

  @override
  void dispose() {
    _carPriceController.dispose();
    _downPaymentController.dispose();
    _interestRateController.dispose();
    _tenureController.dispose();
    _processingFeeController.dispose();
    _insuranceController.dispose();
    _foreclosureChargeController.dispose();
    _resaleValueController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Car Price',
      prefix: '₹',
      controller: _carPriceController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter car price';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Total on-road price of the car',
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
        final carPrice = int.tryParse(_carPriceController.text) ?? 0;
        if (downPayment < (carPrice * 0.20)) {
          return 'Minimum 20% down payment required';
        }
        if (downPayment >= carPrice) {
          return 'Down payment cannot exceed car price';
        }
        return null;
      },
      helperText: 'Minimum 20% of car price',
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
        if (years > 7) {
          return 'Maximum tenure is 7 years';
        }
        return null;
      },
      helperText: 'Duration of loan (Max: 7 years)',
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
      label: 'Annual Insurance Premium',
      prefix: '₹',
      controller: _insuranceController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (_includeInsurance && (value == null || value.isEmpty)) {
          return 'Please enter insurance premium';
        }
        return null;
      },
      helperText: 'Optional: Annual car insurance premium',
      trailing: Switch(
        value: _includeInsurance,
        onChanged: (value) => setState(() => _includeInsurance = value),
      ),
    ),
    CalculatorFormField(
      label: 'Foreclosure Charges',
      suffix: '%',
      controller: _foreclosureChargeController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter foreclosure charges';
        }
        return null;
      },
      helperText: 'Charges if loan is closed before tenure',
    ),
    CalculatorFormField(
      label: 'Expected Resale Value',
      suffix: '%',
      controller: _resaleValueController,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter expected resale value';
        }
        final resalePercent = double.tryParse(value) ?? 0;
        if (resalePercent >= 100) {
          return 'Resale value cannot exceed 100%';
        }
        return null;
      },
      helperText: 'Expected resale value after loan tenure (% of car price)',
    ),
    CalculatorFormField(
      label: 'Monthly Maintenance',
      prefix: '₹',
      controller: _monthlyMaintenanceController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      enabled: _includeMaintenance,
      validator: (value) {
        if (_includeMaintenance && (value == null || value.isEmpty)) {
          return 'Please enter monthly maintenance cost';
        }
        return null;
      },
      helperText: 'Estimated monthly maintenance cost',
      trailing: Switch(
        value: _includeMaintenance,
        onChanged: (value) => setState(() => _includeMaintenance = value),
      ),
    ),
    if (_includeMaintenance) ...[
      CalculatorFormField(
        label: 'Annual Mileage',
        suffix: 'km',
        controller: _annualMileageController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter annual mileage';
          }
          return null;
        },
        helperText: 'Expected annual driving distance',
      ),
      CalculatorFormField(
        label: 'Fuel Efficiency',
        suffix: 'km/L',
        controller: _fuelEfficiencyController,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter fuel efficiency';
          }
          return null;
        },
        helperText: 'Average fuel efficiency of the car',
      ),
      CalculatorFormField(
        label: 'Fuel Price',
        prefix: '₹',
        suffix: '/L',
        controller: _fuelPriceController,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter fuel price';
          }
          return null;
        },
        helperText: 'Current fuel price per litre',
      ),
    ],
    CalculatorFormField(
      label: 'Compare with Lease',
      controller: TextEditingController(),
      trailing: Switch(
        value: _showLeaseComparison,
        onChanged: (value) => setState(() => _showLeaseComparison = value),
      ),
      enabled: false,
      helperText: 'Toggle lease comparison',
    ),
    if (_showLeaseComparison) ...[
      CalculatorFormField(
        label: 'Monthly Lease Payment',
        prefix: '₹',
        controller: _monthlyLeaseController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter monthly lease payment';
          }
          return null;
        },
        helperText: 'Monthly lease rental amount',
      ),
      CalculatorFormField(
        label: 'Lease Down Payment',
        prefix: '₹',
        controller: _leaseDownPaymentController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter lease down payment';
          }
          return null;
        },
        helperText: 'Initial payment for lease',
      ),
    ],
  ];

  @override
  void calculate() {
    // Calculate basic loan parameters
    final carPrice = double.parse(_carPriceController.text);
    final downPayment = double.parse(_downPaymentController.text);
    final interestRate = double.parse(_interestRateController.text);
    final years = int.parse(_tenureController.text);
    final processingFeePercent = double.parse(_processingFeeController.text);
    final foreclosureCharges = double.parse(_foreclosureChargeController.text);
    final resalePercent = double.parse(_resaleValueController.text);

    // Calculate loan and payment details
    final loanAmount = carPrice - downPayment;
    final processingFee = loanAmount * processingFeePercent / 100;
    final monthlyRate = interestRate / (12 * 100);
    final months = years * 12;

    // Calculate EMI
    final double emi =
        loanAmount *
        monthlyRate *
        pow(1 + monthlyRate, months) /
        (pow(1 + monthlyRate, months) - 1);

    final totalPayment = emi * months;
    final totalInterest = totalPayment - loanAmount;

    // Insurance calculation
    double annualInsurance = 0;
    if (_includeInsurance && _insuranceController.text.isNotEmpty) {
      annualInsurance = double.parse(_insuranceController.text);
    }

    // Maintenance and fuel cost calculation
    double monthlyMaintenance = 0;
    double monthlyFuelCost = 0;
    if (_includeMaintenance) {
      if (_monthlyMaintenanceController.text.isNotEmpty) {
        monthlyMaintenance = double.parse(_monthlyMaintenanceController.text);
      }

      if (_annualMileageController.text.isNotEmpty &&
          _fuelEfficiencyController.text.isNotEmpty &&
          _fuelPriceController.text.isNotEmpty) {
        final annualMileage = double.parse(_annualMileageController.text);
        final fuelEfficiency = double.parse(_fuelEfficiencyController.text);
        final fuelPrice = double.parse(_fuelPriceController.text);

        monthlyFuelCost = (annualMileage / fuelEfficiency * fuelPrice) / 12;
      }
    }

    // Lease comparison calculation
    double totalLeasePayment = 0;
    if (_showLeaseComparison &&
        _monthlyLeaseController.text.isNotEmpty &&
        _leaseDownPaymentController.text.isNotEmpty) {
      final monthlyLease = double.parse(_monthlyLeaseController.text);
      final leaseDownPayment = double.parse(_leaseDownPaymentController.text);
      totalLeasePayment = (monthlyLease * months) + leaseDownPayment;
    }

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

    // Investment comparison calculation
    double investmentReturns = 0;
    if (_showInvestmentComparison) {
      final investmentRate =
          double.parse(_investmentReturnController.text) / 100;
      final monthlyInvestment = emi;
      // Calculate returns using compound interest formula
      investmentReturns =
          monthlyInvestment *
          ((pow(1 + (investmentRate / 12), months) - 1) /
              (investmentRate / 12));
    }

    // Tax benefits calculation
    double taxSavings = 0;
    if (_showTaxBenefits && _taxBracketController.text.isNotEmpty) {
      final taxRate = double.parse(_taxBracketController.text) / 100;
      // Section 80C benefit on principal (max 1.5L per year)
      final principal80C = min(150000.0, loanAmount / years);
      final principalTaxBenefit = principal80C * taxRate;

      // Interest deduction benefit (max 2L per year)
      final interestDeduction = min(200000.0, totalInterest / years);
      final interestTaxBenefit = interestDeduction * taxRate;

      taxSavings = (principalTaxBenefit + interestTaxBenefit) * years;
    }

    // Eco-friendly vehicle benefits
    if (_isEcoFriendly) {
      // Calculate fuel savings (assuming 30% better efficiency)
      final regularFuelCost = monthlyFuelCost * months;
      final ecoFuelCost = regularFuelCost * 0.7;
      _ecoSavings['fuelSavings'] = regularFuelCost - ecoFuelCost;

      // Government incentives (assuming 10% of vehicle cost)
      _ecoSavings['taxBenefits'] = carPrice * 0.1;

      // Maintenance savings (assuming 20% lower)
      _ecoSavings['maintenanceSavings'] = monthlyMaintenance * months * 0.2;

      // Carbon credits (rough estimate)
      _ecoSavings['carbonCredits'] = (regularFuelCost - ecoFuelCost) * 0.05;
    }

    // Calculate resale value depreciation
    final resaleValue = carPrice * resalePercent / 100;
    final totalDepreciation = carPrice - resaleValue;
    final yearlyDepreciation = totalDepreciation / years;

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

    // Calculate foreclosure scenarios
    Map<String, Map<String, dynamic>> foreclosureScenarios = {};
    for (int i = 1; i <= years; i++) {
      double remainingPrincipal = _yearlyBreakdown![i - 1]['remainingLoan'];
      double foreclosureCharge = remainingPrincipal * foreclosureCharges / 100;
      foreclosureScenarios['Year $i'] = {
        'remainingLoan': remainingPrincipal,
        'foreclosureCharge': foreclosureCharge,
        'totalPayment':
            _yearlyBreakdown![i - 1]['totalPaid'] + foreclosureCharge,
        'savings':
            totalPayment -
            (_yearlyBreakdown![i - 1]['totalPaid'] + foreclosureCharge),
      };
    }

    final totalMonthlyExpenses =
        emi + (monthlyMaintenance) + monthlyFuelCost + (annualInsurance / 12);

    setState(() {
      _results = [
        CalculatorResult(
          label: 'Monthly EMI',
          value: emi,
          highlight: true,
          description: 'Monthly installment amount',
        ),
        if (_showInvestmentComparison) ...[
          CalculatorResult(
            label: 'Investment Analysis',
            value: 0,
            highlight: true,
            description: 'Investment vs Loan Comparison',
          ),
          CalculatorResult(
            label: 'Total Investment Returns',
            value: investmentReturns,
            highlight: true,
            description:
                'If EMI amount invested at ${_investmentReturnController.text}%',
          ),
          CalculatorResult(
            label: 'Net Difference',
            value: investmentReturns - (totalPayment + processingFee),
            description: 'Investment returns - Total loan payment',
            highlight: true,
          ),
        ],
        if (_showTaxBenefits) ...[
          CalculatorResult(
            label: 'Tax Benefits',
            value: taxSavings,
            highlight: true,
            description: 'Total tax savings over loan tenure',
          ),
          CalculatorResult(
            label: 'Net Cost After Tax',
            value: (totalPayment + processingFee) - taxSavings,
            description: 'Total cost after tax benefits',
          ),
        ],
        if (_isEcoFriendly) ...[
          CalculatorResult(
            label: 'Eco-friendly Benefits',
            value:
                _ecoSavings['fuelSavings']! +
                _ecoSavings['taxBenefits']! +
                _ecoSavings['maintenanceSavings']! +
                _ecoSavings['carbonCredits']!,
            highlight: true,
            description: 'Total eco-friendly vehicle benefits',
          ),
          CalculatorResult(
            label: 'Fuel Savings',
            value: _ecoSavings['fuelSavings']!,
            description: 'Savings from better fuel efficiency',
          ),
          CalculatorResult(
            label: 'Tax Benefits',
            value: _ecoSavings['taxBenefits']!,
            description: 'Government incentives for eco-friendly vehicles',
          ),
          CalculatorResult(
            label: 'Maintenance Savings',
            value: _ecoSavings['maintenanceSavings']!,
            description: 'Lower maintenance costs',
          ),
          CalculatorResult(
            label: 'Carbon Credits',
            value: _ecoSavings['carbonCredits']!,
            description: 'Estimated carbon credit benefits',
          ),
          CalculatorResult(
            label: 'Net Cost After Benefits',
            value:
                (totalPayment + processingFee) -
                (_ecoSavings['fuelSavings']! +
                    _ecoSavings['taxBenefits']! +
                    _ecoSavings['maintenanceSavings']! +
                    _ecoSavings['carbonCredits']!),
            highlight: true,
            description: 'Total cost after eco-friendly benefits',
          ),
        ],
        if (_includeMaintenance) ...[
          CalculatorResult(
            label: 'Monthly Maintenance',
            value: monthlyMaintenance + monthlyFuelCost,
            description: 'Maintenance + Fuel costs',
          ),
        ],
        if (_includeInsurance)
          CalculatorResult(
            label: 'Monthly Insurance',
            value: annualInsurance / 12,
            description: 'Insurance premium per month',
          ),
        CalculatorResult(
          label: 'Total Monthly Cost',
          value: totalMonthlyExpenses,
          highlight: true,
          description: 'EMI + Insurance + Maintenance',
        ),
        CalculatorResult(label: 'Loan Details', value: 0, isSection: true),
        CalculatorResult(
          label: 'Loan Amount',
          value: loanAmount,
          description: 'Principal loan amount',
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
            value: annualInsurance * years,
            description: 'Insurance premium for $years years',
          ),
        if (_includeMaintenance)
          CalculatorResult(
            label: 'Total Maintenance',
            value: (monthlyMaintenance + monthlyFuelCost) * months,
            description: 'Total maintenance over $years years',
          ),
        CalculatorResult(
          label: 'Total Cost of Ownership',
          value: (totalMonthlyExpenses * months) + processingFee,
          highlight: true,
          description: 'All inclusive total cost',
        ),
        if (_showLeaseComparison && totalLeasePayment > 0) ...[
          CalculatorResult(
            label: 'Lease Comparison',
            value: 0,
            isSection: true,
          ),
          CalculatorResult(
            label: 'Total Lease Cost',
            value: totalLeasePayment,
            description: 'Total lease payments + down payment',
          ),
          CalculatorResult(
            label: 'Buy vs Lease Difference',
            value: (totalMonthlyExpenses * months) - totalLeasePayment,
            description: 'Positive means buying costs more',
            highlight: true,
          ),
        ],
        CalculatorResult(label: 'Value Analysis', value: 0, isSection: true),
        CalculatorResult(
          label: 'Cost of Car',
          value: carPrice,
          description: 'Total on-road price',
        ),
        CalculatorResult(
          label: 'Expected Resale Value',
          value: resaleValue,
          description: 'After $years years (${resalePercent}% of price)',
        ),
        CalculatorResult(
          label: 'Total Depreciation',
          value: totalDepreciation,
          description: 'Value depreciation over $years years',
        ),
        CalculatorResult(
          label: 'Yearly Depreciation',
          value: yearlyDepreciation,
          description: 'Average depreciation per year',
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
                      'Swipe to see yearly loan amortization →',
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 200,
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
                              width: 160,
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
                                    'Balance: ₹${year['remainingLoan'].toInt()}',
                                  ),
                                  const Divider(),
                                  Text(
                                    'Paid: ₹${year['totalPaid'].toInt()}',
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
          if (_selectedYear > 0)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Foreclosure Analysis - Year $_selectedYear',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Remaining Principal: ₹${_yearlyBreakdown![_selectedYear - 1]['remainingLoan'].toInt()}',
                    ),
                    Text(
                      'Foreclosure Charge: ₹${(_yearlyBreakdown![_selectedYear - 1]['remainingLoan'] * double.parse(_foreclosureChargeController.text) / 100).toInt()}',
                    ),
                    Text(
                      'Total Paid so far: ₹${_yearlyBreakdown![_selectedYear - 1]['totalPaid'].toInt()}',
                    ),
                    const Divider(),
                    Text(
                      'Potential Savings: ₹${(double.parse(_carPriceController.text) - _yearlyBreakdown![_selectedYear - 1]['totalPaid']).toInt()}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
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
                  'Car Value Analysis',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: double.parse(_resaleValueController.text) / 100,
                  backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  'Original Price: ₹${double.parse(_carPriceController.text).toInt()}',
                ),
                Text(
                  'Resale Value: ₹${(double.parse(_carPriceController.text) * double.parse(_resaleValueController.text) / 100).toInt()}',
                ),
                Text(
                  'Total Depreciation: ₹${(double.parse(_carPriceController.text) * (100 - double.parse(_resaleValueController.text)) / 100).toInt()}',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Car Ownership Tips',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Loan Advice:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text('• Higher down payment reduces EMI burden'),
                const Text('• Compare interest rates across lenders'),
                const Text('• Check for pre-payment penalties'),
                const Text('• Negotiate processing fees'),
                const SizedBox(height: 8),
                const Text(
                  'Insurance Tips:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text('• Consider comprehensive insurance'),
                const Text('• Compare zero depreciation policies'),
                const Text('• Check for NCB transfer options'),
                const SizedBox(height: 8),
                const Text(
                  'Maintenance Guide:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text('• Regular servicing saves long-term costs'),
                const Text('• Keep track of warranty coverage'),
                const Text('• Monitor fuel efficiency regularly'),
                const Text('• Budget for unexpected repairs'),
                const SizedBox(height: 8),
                const Text(
                  'Value Protection:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text('• Plan for value depreciation'),
                const Text('• Research resale value trends'),
                const Text('• Maintain service records'),
                const Text('• Consider extended warranty'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
