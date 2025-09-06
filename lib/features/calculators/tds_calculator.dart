import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class TDSCalculator extends CalculatorScreen {
  const TDSCalculator({super.key}) : super(title: 'TDS Calculator');

  @override
  ConsumerState<CalculatorScreen> createState() => _TDSCalculatorState();
}

class _TDSCalculatorState extends CalculatorScreenState<TDSCalculator> {
  final _amountController = TextEditingController();
  String _selectedSection = '194J'; // Default section
  bool _isPanAvailable = true;
  bool _isTanAvailable = true;

  List<CalculatorResult>? _results;

  // TDS sections and their rates
  final Map<String, Map<String, dynamic>> _tdsRates = {
    '194J': {
      'title': 'Professional/Technical Services',
      'rate': 10.0,
      'noPanRate': 20.0,
      'threshold': 30000,
      'description': 'Fees for professional or technical services',
    },
    '194C': {
      'title': 'Contracts',
      'rate': 2.0,
      'noPanRate': 20.0,
      'threshold': 30000,
      'description': 'Payments to contractors and sub-contractors',
    },
    '194I': {
      'title': 'Rent',
      'rate': 10.0,
      'noPanRate': 20.0,
      'threshold': 240000,
      'description': 'Rent for plant/machinery/equipment or land/building',
    },
    '194H': {
      'title': 'Commission/Brokerage',
      'rate': 5.0,
      'noPanRate': 20.0,
      'threshold': 15000,
      'description': 'Commission or brokerage payments',
    },
    '194A': {
      'title': 'Interest',
      'rate': 10.0,
      'noPanRate': 20.0,
      'threshold': 40000,
      'description': 'Interest other than interest on securities',
    },
  };

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Payment Amount',
      prefix: '₹',
      controller: _amountController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter payment amount';
        }
        final amount = double.tryParse(value);
        if (amount != null &&
            amount < _tdsRates[_selectedSection]!['threshold']) {
          return 'Amount below threshold of ₹${_tdsRates[_selectedSection]!['threshold']}';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Total payment amount before TDS',
    ),
  ];

  @override
  void calculate() {
    final amount = double.parse(_amountController.text);
    final section = _tdsRates[_selectedSection]!;

    // Determine applicable rate
    final baseRate = section['rate'];
    final noPanRate = section['noPanRate'];
    final applicableRate = !_isPanAvailable ? noPanRate : baseRate;

    // Calculate TDS amount
    final tdsAmount = (amount * applicableRate / 100);

    // Calculate surcharge and cess if applicable (for amounts above ₹50L)
    double surcharge = 0;
    if (amount > 5000000) {
      surcharge = tdsAmount * 0.10; // 10% surcharge for payments above 50L
    }

    // Health and Education Cess (4% on TDS + surcharge)
    final cess = (tdsAmount + surcharge) * 0.04;

    // Total TDS including surcharge and cess
    final totalTds = tdsAmount + surcharge + cess;

    setState(() {
      _results = [
        CalculatorResult(
          label: 'TDS Amount',
          value: totalTds,
          highlight: true,
          description: 'Total tax to be deducted',
        ),
        CalculatorResult(
          label: 'Net Amount',
          value: amount - totalTds,
          description: 'Amount after TDS deduction',
        ),
        CalculatorResult(
          label: 'Basic TDS',
          value: tdsAmount,
          description: 'TDS at ${applicableRate.toStringAsFixed(1)}%',
        ),
        if (surcharge > 0)
          CalculatorResult(
            label: 'Surcharge',
            value: surcharge,
            description: '10% on TDS amount',
          ),
        CalculatorResult(
          label: 'Health & Education Cess',
          value: cess,
          description: '4% on TDS + surcharge',
        ),
        CalculatorResult(
          label: 'Effective Rate',
          value: (totalTds / amount * 100),
          isPercentage: true,
          description: 'Overall deduction rate',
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
                Text(
                  'TDS Parameters',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedSection,
                  decoration: const InputDecoration(
                    labelText: 'TDS Section',
                    border: OutlineInputBorder(),
                  ),
                  items: _tdsRates.entries.map((entry) {
                    return DropdownMenuItem(
                      value: entry.key,
                      child: Text('${entry.key} - ${entry.value['title']}'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedSection = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CheckboxListTile(
                        title: const Text('PAN Available'),
                        value: _isPanAvailable,
                        onChanged: (value) {
                          setState(() {
                            _isPanAvailable = value!;
                          });
                        },
                      ),
                    ),
                    Expanded(
                      child: CheckboxListTile(
                        title: const Text('TAN Available'),
                        value: _isTanAvailable,
                        onChanged: (value) {
                          setState(() {
                            _isTanAvailable = value!;
                          });
                        },
                      ),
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
                  'Section Details',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text('Section: $_selectedSection'),
                Text('Purpose: ${_tdsRates[_selectedSection]!['description']}'),
                Text(
                  'Threshold: ₹${_tdsRates[_selectedSection]!['threshold']}',
                ),
                Text('Base Rate: ${_tdsRates[_selectedSection]!['rate']}%'),
                if (!_isPanAvailable)
                  Text(
                    'Higher Rate: ${_tdsRates[_selectedSection]!['noPanRate']}% (No PAN)',
                  ),
                const Divider(),
                const Text(
                  'Note: Additional surcharge applies on payments above ₹50L',
                ),
                const Text(
                  'Health & Education Cess of 4% applies on TDS amount',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
