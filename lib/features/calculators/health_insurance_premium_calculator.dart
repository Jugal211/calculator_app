import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class HealthInsurancePremiumCalculator extends CalculatorScreen {
  const HealthInsurancePremiumCalculator({super.key})
    : super(title: 'Health Insurance Premium Calculator');

  @override
  State<CalculatorScreen> createState() =>
      _HealthInsurancePremiumCalculatorState();
}

class _HealthInsurancePremiumCalculatorState
    extends CalculatorScreenState<HealthInsurancePremiumCalculator> {
  final _formKey = GlobalKey<FormState>();
  final _coverAmountController = TextEditingController();
  final _selfAgeController = TextEditingController();
  final _spouseAgeController = TextEditingController();
  final _childrenCountController = TextEditingController(text: '0');
  final _parentAgeController = TextEditingController();
  final _parentInLawAgeController = TextEditingController();
  final _pinCodeController = TextEditingController();

  bool _hasSpouse = false;
  bool _includeParents = false;
  bool _includeParentsInLaw = false;
  bool _hasPreExistingConditions = false;
  bool _includeMaternity = false;
  bool _optForCoPayment = false;
  String _roomType = 'Single Private';
  String _zone = 'Tier 1'; // Tier 1, 2, or 3

  final List<String> _roomTypes = [
    'Single Private',
    'Shared Room',
    'General Ward',
  ];

  final List<String> _zones = ['Tier 1', 'Tier 2', 'Tier 3'];

  List<CalculatorResult>? _results;

  @override
  void dispose() {
    _coverAmountController.dispose();
    _selfAgeController.dispose();
    _spouseAgeController.dispose();
    _childrenCountController.dispose();
    _parentAgeController.dispose();
    _parentInLawAgeController.dispose();
    _pinCodeController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
    CalculatorFormField(
      label: 'Cover Amount',
      prefix: '₹',
      controller: _coverAmountController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter cover amount';
        }
        final amount = int.tryParse(value) ?? 0;
        if (amount < 100000) {
          return 'Minimum cover is ₹1,00,000';
        }
        if (amount > 50000000) {
          return 'Maximum cover is ₹5,00,00,000';
        }
        return null;
      },
      autofocus: true,
      helperText: 'Sum insured amount',
    ),
    CalculatorFormField(
      label: 'Your Age',
      controller: _selfAgeController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your age';
        }
        final age = int.tryParse(value) ?? 0;
        if (age < 18) {
          return 'Minimum age is 18 years';
        }
        if (age > 70) {
          return 'Maximum age is 70 years';
        }
        return null;
      },
      helperText: 'Your current age (18-70 years)',
    ),
    CalculatorFormField(
      label: 'Include Spouse',
      controller: TextEditingController(),
      trailing: Switch(
        value: _hasSpouse,
        onChanged: (value) => setState(() => _hasSpouse = value),
      ),
      enabled: false,
      helperText: 'Add spouse to policy',
    ),
    if (_hasSpouse)
      CalculatorFormField(
        label: 'Spouse Age',
        controller: _spouseAgeController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter spouse age';
          }
          final age = int.tryParse(value) ?? 0;
          if (age < 18) {
            return 'Minimum age is 18 years';
          }
          if (age > 70) {
            return 'Maximum age is 70 years';
          }
          return null;
        },
        helperText: 'Spouse age (18-70 years)',
      ),
    CalculatorFormField(
      label: 'Number of Children',
      controller: _childrenCountController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter number of children';
        }
        final count = int.tryParse(value) ?? 0;
        if (count > 4) {
          return 'Maximum 4 children allowed';
        }
        return null;
      },
      helperText: 'Children to be covered (max 4)',
    ),
    CalculatorFormField(
      label: 'Include Parents',
      controller: TextEditingController(),
      trailing: Switch(
        value: _includeParents,
        onChanged: (value) => setState(() => _includeParents = value),
      ),
      enabled: false,
      helperText: 'Add parents to policy',
    ),
    if (_includeParents)
      CalculatorFormField(
        label: 'Parent Age',
        controller: _parentAgeController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter parent age';
          }
          final age = int.tryParse(value) ?? 0;
          if (age > 85) {
            return 'Maximum age is 85 years';
          }
          return null;
        },
        helperText: 'Eldest parent age (max 85 years)',
      ),
    CalculatorFormField(
      label: 'Include Parents-in-law',
      controller: TextEditingController(),
      trailing: Switch(
        value: _includeParentsInLaw,
        onChanged: (value) => setState(() => _includeParentsInLaw = value),
      ),
      enabled: false,
      helperText: 'Add parents-in-law to policy',
    ),
    if (_includeParentsInLaw)
      CalculatorFormField(
        label: 'Parent-in-law Age',
        controller: _parentInLawAgeController,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter parent-in-law age';
          }
          final age = int.tryParse(value) ?? 0;
          if (age > 85) {
            return 'Maximum age is 85 years';
          }
          return null;
        },
        helperText: 'Eldest parent-in-law age (max 85 years)',
      ),
    CalculatorFormField(
      label: 'Pre-existing Conditions',
      controller: TextEditingController(),
      trailing: Switch(
        value: _hasPreExistingConditions,
        onChanged: (value) => setState(() => _hasPreExistingConditions = value),
      ),
      enabled: false,
      helperText: 'Any pre-existing diseases',
    ),
    CalculatorFormField(
      label: 'Room Type',
      controller: TextEditingController(),
      suffixWidget: DropdownButton<String>(
        value: _roomType,
        items: _roomTypes
            .map((type) => DropdownMenuItem(value: type, child: Text(type)))
            .toList(),
        onChanged: (value) => setState(() => _roomType = value!),
      ),
      enabled: false,
      helperText: 'Hospital room category',
    ),
    CalculatorFormField(
      label: 'Zone',
      controller: TextEditingController(),
      suffixWidget: DropdownButton<String>(
        value: _zone,
        items: _zones
            .map((zone) => DropdownMenuItem(value: zone, child: Text(zone)))
            .toList(),
        onChanged: (value) => setState(() => _zone = value!),
      ),
      enabled: false,
      helperText: 'City tier based on pincode',
    ),
    CalculatorFormField(
      label: 'PIN Code',
      controller: _pinCodeController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter PIN code';
        }
        if (value.length != 6) {
          return 'PIN code must be 6 digits';
        }
        return null;
      },
      helperText: 'Your area PIN code',
    ),
    CalculatorFormField(
      label: 'Maternity Cover',
      controller: TextEditingController(),
      trailing: Switch(
        value: _includeMaternity,
        onChanged: (value) => setState(() => _includeMaternity = value),
      ),
      enabled: false,
      helperText: 'Include maternity benefits',
    ),
    CalculatorFormField(
      label: 'Co-payment Option',
      controller: TextEditingController(),
      trailing: Switch(
        value: _optForCoPayment,
        onChanged: (value) => setState(() => _optForCoPayment = value),
      ),
      enabled: false,
      helperText: '10% co-pay for lower premium',
    ),
  ];

  @override
  void calculate() {
    if (!_formKey.currentState!.validate()) return;

    // Parse input values
    final coverAmount = double.parse(_coverAmountController.text);
    final selfAge = int.parse(_selfAgeController.text);
    final childrenCount = int.parse(_childrenCountController.text);

    // Base premium calculation
    double basePremium = 0;

    // Self premium based on age and cover
    basePremium += _calculateAgePremium(selfAge, coverAmount);

    // Spouse premium
    double? spousePremium;
    if (_hasSpouse && _spouseAgeController.text.isNotEmpty) {
      final spouseAge = int.parse(_spouseAgeController.text);
      spousePremium = _calculateAgePremium(spouseAge, coverAmount);
      basePremium += spousePremium;
    }

    // Children premium (usually flat rate up to 25 years)
    double childrenPremium = 0;
    if (childrenCount > 0) {
      childrenPremium =
          childrenCount * (coverAmount * 0.0005); // 0.05% per child
      basePremium += childrenPremium;
    }

    // Parents premium
    double? parentsPremium;
    if (_includeParents && _parentAgeController.text.isNotEmpty) {
      final parentAge = int.parse(_parentAgeController.text);
      parentsPremium =
          _calculateAgePremium(parentAge, coverAmount) * 1.5; // 50% loading
      basePremium += parentsPremium;
    }

    // Parents-in-law premium
    double? parentsInLawPremium;
    if (_includeParentsInLaw && _parentInLawAgeController.text.isNotEmpty) {
      final parentInLawAge = int.parse(_parentInLawAgeController.text);
      parentsInLawPremium =
          _calculateAgePremium(parentInLawAge, coverAmount) * 1.5;
      basePremium += parentsInLawPremium;
    }

    // Apply zone multiplier
    double zoneMultiplier = 1.0;
    switch (_zone) {
      case 'Tier 1':
        zoneMultiplier = 1.2;
        break;
      case 'Tier 2':
        zoneMultiplier = 1.0;
        break;
      case 'Tier 3':
        zoneMultiplier = 0.9;
        break;
    }
    basePremium *= zoneMultiplier;

    // Room type adjustment
    double roomTypeMultiplier = 1.0;
    switch (_roomType) {
      case 'Single Private':
        roomTypeMultiplier = 1.2;
        break;
      case 'Shared Room':
        roomTypeMultiplier = 1.0;
        break;
      case 'General Ward':
        roomTypeMultiplier = 0.8;
        break;
    }
    basePremium *= roomTypeMultiplier;

    // Pre-existing conditions loading
    if (_hasPreExistingConditions) {
      basePremium *= 1.3; // 30% loading
    }

    // Maternity cover addition
    double maternityPremium = 0;
    if (_includeMaternity) {
      maternityPremium = coverAmount * 0.05; // 5% of sum insured
      basePremium += maternityPremium;
    }

    // Co-payment discount
    double coPaymentDiscount = 0;
    if (_optForCoPayment) {
      coPaymentDiscount = basePremium * 0.15; // 15% discount
      basePremium -= coPaymentDiscount;
    }

    // Calculate tax
    final gst = basePremium * 0.18; // 18% GST
    final totalPremium = basePremium + gst;

    // Calculate monthly premium options
    final monthlyPremium = totalPremium * 0.09; // 9% of annual for monthly
    final quarterlyPremium =
        totalPremium * 0.265; // 26.5% of annual for quarterly
    final halfYearlyPremium =
        totalPremium * 0.52; // 52% of annual for half-yearly

    setState(() {
      _results = [
        CalculatorResult(label: 'Base Premium', value: 0, isSection: true),
        CalculatorResult(
          label: 'Self Premium',
          value: _calculateAgePremium(selfAge, coverAmount),
          description: 'Premium for primary insured',
        ),
        if (spousePremium != null)
          CalculatorResult(
            label: 'Spouse Premium',
            value: spousePremium,
            description: 'Premium for spouse',
          ),
        if (childrenCount > 0)
          CalculatorResult(
            label: 'Children Premium',
            value: childrenPremium,
            description: 'Premium for $childrenCount child(ren)',
          ),
        if (parentsPremium != null)
          CalculatorResult(
            label: 'Parents Premium',
            value: parentsPremium,
            description: 'Premium for parents',
          ),
        if (parentsInLawPremium != null)
          CalculatorResult(
            label: 'Parents-in-law Premium',
            value: parentsInLawPremium,
            description: 'Premium for parents-in-law',
          ),
        CalculatorResult(
          label: 'Location Factor',
          value: zoneMultiplier,
          description: '$_zone city multiplier',
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Room Type Factor',
          value: roomTypeMultiplier,
          description: '$_roomType room multiplier',
          isCurrency: false,
        ),
        if (_includeMaternity)
          CalculatorResult(
            label: 'Maternity Premium',
            value: maternityPremium,
            description: 'Additional for maternity cover',
          ),
        if (_optForCoPayment)
          CalculatorResult(
            label: 'Co-pay Discount',
            value: coPaymentDiscount,
            description: 'Discount for 10% co-payment',
          ),
        CalculatorResult(
          label: 'Base Premium',
          value: basePremium,
          description: 'Premium before tax',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Tax & Final Premium',
          value: 0,
          isSection: true,
        ),
        CalculatorResult(
          label: 'GST (18%)',
          value: gst,
          description: 'Tax amount',
        ),
        CalculatorResult(
          label: 'Total Premium',
          value: totalPremium,
          description: 'Final annual premium',
          highlight: true,
        ),
        CalculatorResult(label: 'Payment Options', value: 0, isSection: true),
        CalculatorResult(
          label: 'Monthly Option',
          value: monthlyPremium,
          description: '9% of annual premium',
        ),
        CalculatorResult(
          label: 'Quarterly Option',
          value: quarterlyPremium,
          description: '26.5% of annual premium',
        ),
        CalculatorResult(
          label: 'Half-yearly Option',
          value: halfYearlyPremium,
          description: '52% of annual premium',
        ),
        CalculatorResult(label: 'Coverage Analysis', value: 0, isSection: true),
        CalculatorResult(
          label: 'Premium to Cover Ratio',
          value: (totalPremium / coverAmount) * 100,
          description: 'Premium as % of sum insured',
          isPercentage: true,
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Per Person Cover',
          value: _calculatePerPersonCover(coverAmount),
          description: 'Average cover per person',
        ),
        CalculatorResult(
          label: 'Per Day Cost',
          value: totalPremium / 365,
          description: 'Daily cost of insurance',
        ),
      ];
    });
  }

  double _calculateAgePremium(int age, double coverAmount) {
    double rate;
    if (age <= 25) {
      rate = 0.01; // 1%
    } else if (age <= 35) {
      rate = 0.015; // 1.5%
    } else if (age <= 45) {
      rate = 0.02; // 2%
    } else if (age <= 55) {
      rate = 0.025; // 2.5%
    } else if (age <= 65) {
      rate = 0.035; // 3.5%
    } else {
      rate = 0.045; // 4.5%
    }
    return coverAmount * rate;
  }

  double _calculatePerPersonCover(double totalCover) {
    int memberCount = 1; // Self
    if (_hasSpouse) memberCount++;
    memberCount += int.parse(_childrenCountController.text);
    if (_includeParents) memberCount += 2;
    if (_includeParentsInLaw) memberCount += 2;
    return totalCover / memberCount;
  }

  @override
  Widget buildResults() {
    if (_results == null) {
      return const SizedBox.shrink();
    }

    return CalculatorResultsCard(results: _results!);
  }
}
