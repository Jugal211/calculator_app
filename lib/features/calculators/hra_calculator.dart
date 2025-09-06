import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class HRACalculator extends CalculatorScreen {
  const HRACalculator({super.key}) : super(title: 'HRA Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _HRACalculatorState();
}

class _HRACalculatorState extends CalculatorScreenState<HRACalculator> {
  final _basicSalaryController = TextEditingController();
  final _hraReceivedController = TextEditingController();
  final _rentPaidController = TextEditingController();
  final _daController = TextEditingController();

  String _cityType = 'metro'; // metro or non-metro
  List<CalculatorResult>? _results;

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Basic Salary (Monthly)',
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
      helperText: 'Monthly basic salary amount',
    ),
    CalculatorFormField(
      label: 'HRA Received (Monthly)',
      prefix: '₹',
      controller: _hraReceivedController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter HRA received';
        }
        return null;
      },
      helperText: 'Monthly HRA received from employer',
    ),
    CalculatorFormField(
      label: 'Rent Paid (Monthly)',
      prefix: '₹',
      controller: _rentPaidController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter rent paid';
        }
        return null;
      },
      helperText: 'Monthly rent paid to landlord',
    ),
    CalculatorFormField(
      label: 'DA if applicable (Monthly)',
      prefix: '₹',
      controller: _daController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Dearness Allowance (if applicable)',
    ),
  ];

  double _calculateHRAExemption(
    double basicSalary,
    double hraReceived,
    double rentPaid,
    double da,
    bool isMetro,
  ) {
    // Calculate HRA exemption based on three conditions
    final actualHRA = hraReceived * 12;
    final excessRent = (rentPaid - (0.1 * (basicSalary + da))) * 12;
    final salaryPercent = ((basicSalary + da) * (isMetro ? 0.5 : 0.4)) * 12;

    // HRA exemption is minimum of the three
    return [
      actualHRA,
      excessRent,
      salaryPercent,
    ].where((amount) => amount > 0).reduce((a, b) => a < b ? a : b);
  }

  @override
  void calculate() {
    final basicSalary = double.parse(_basicSalaryController.text);
    final hraReceived = double.parse(_hraReceivedController.text);
    final rentPaid = double.parse(_rentPaidController.text);
    final da = double.tryParse(_daController.text) ?? 0;

    final isMetro = _cityType == 'metro';

    // Calculate annual HRA
    final annualHRA = hraReceived * 12;

    // Calculate exemption
    final exemption = _calculateHRAExemption(
      basicSalary,
      hraReceived,
      rentPaid,
      da,
      isMetro,
    );

    // Calculate taxable HRA
    final taxableHRA = annualHRA - exemption;

    // Calculate 10% of basic for comparison
    final tenPercentBasic = (basicSalary + da) * 0.1 * 12;

    setState(() {
      _results = [
        CalculatorResult(
          label: 'HRA Exemption',
          value: exemption,
          highlight: true,
          description: 'Tax-exempt HRA amount per year',
        ),
        CalculatorResult(
          label: 'Taxable HRA',
          value: taxableHRA,
          description: 'HRA amount to be taxed',
        ),
        CalculatorResult(
          label: 'Total Annual HRA',
          value: annualHRA,
          description: 'Total HRA received in a year',
        ),
        CalculatorResult(
          label: 'Monthly Exemption',
          value: exemption / 12,
          description: 'Tax-exempt amount per month',
        ),
        CalculatorResult(
          label: '10% of Basic+DA',
          value: tenPercentBasic,
          description: 'Minimum rent for exemption',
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
                      'City Type',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'metro', label: Text('Metro')),
                        ButtonSegment(
                          value: 'non-metro',
                          label: Text('Non-Metro'),
                        ),
                      ],
                      selected: {_cityType},
                      onSelectionChanged: (Set<String> selected) {
                        setState(() {
                          _cityType = selected.first;
                        });
                      },
                    ),
                  ],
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
                  'HRA Exemption Rules',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text('Exemption is minimum of:'),
                const Text('• Actual HRA received'),
                const Text('• Rent paid minus 10% of Basic + DA'),
                const Text('• 50% of Basic + DA (Metro cities)'),
                const Text('• 40% of Basic + DA (Non-metro cities)'),
                const SizedBox(height: 8),
                const Text('Metro cities: Delhi-NCR, Mumbai, Kolkata, Chennai'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
