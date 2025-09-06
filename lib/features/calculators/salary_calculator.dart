import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:calculator_app/core/widgets/calculator_screen.dart';
import 'package:calculator_app/core/widgets/calculator_results.dart';

class SalaryCalculator extends CalculatorScreen {
  const SalaryCalculator({super.key}) : super(title: 'Salary Calculator');

  @override
  State<CalculatorScreen> createState() => _SalaryCalculatorState();
}

class _SalaryCalculatorState extends CalculatorScreenState<SalaryCalculator> {
  final _basicSalaryController = TextEditingController();
  final _hraController = TextEditingController();
  final _daController = TextEditingController(text: '0');
  final _leaveTravelAllowanceController = TextEditingController(text: '0');
  final _specialAllowanceController = TextEditingController(text: '0');
  final _variablePayController = TextEditingController(text: '0');
  final _overtimeRateController = TextEditingController(text: '0');
  final _overtimeHoursController = TextEditingController(text: '0');
  final _pfContributionController = TextEditingController(text: '12');
  final _professionalTaxController = TextEditingController(text: '200');

  bool _isIncludingPF = true;
  bool _isIncludingESIC = false;
  bool _isIncludingMediClaim = false;

  List<CalculatorResult>? _results;

  @override
  void dispose() {
    _basicSalaryController.dispose();
    _hraController.dispose();
    _daController.dispose();
    _leaveTravelAllowanceController.dispose();
    _specialAllowanceController.dispose();
    _variablePayController.dispose();
    _overtimeRateController.dispose();
    _overtimeHoursController.dispose();
    _pfContributionController.dispose();
    _professionalTaxController.dispose();
    super.dispose();
  }

  @override
  List<CalculatorFormField> get fields => [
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
      helperText: 'Monthly basic salary',
    ),
    CalculatorFormField(
      label: 'HRA',
      prefix: '₹',
      controller: _hraController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'House Rent Allowance',
    ),
    CalculatorFormField(
      label: 'DA',
      prefix: '₹',
      controller: _daController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Dearness Allowance',
    ),
    CalculatorFormField(
      label: 'LTA',
      prefix: '₹',
      controller: _leaveTravelAllowanceController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Leave Travel Allowance',
    ),
    CalculatorFormField(
      label: 'Special Allowance',
      prefix: '₹',
      controller: _specialAllowanceController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Any additional allowances',
    ),
    CalculatorFormField(
      label: 'Variable Pay',
      prefix: '₹',
      controller: _variablePayController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Bonus, incentives etc. (monthly)',
    ),
    CalculatorFormField(
      label: 'Overtime Hours',
      controller: _overtimeHoursController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Monthly overtime hours',
    ),
    CalculatorFormField(
      label: 'Overtime Rate',
      prefix: '₹',
      controller: _overtimeRateController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Per hour overtime rate',
    ),
    CalculatorFormField(
      label: 'PF Contribution',
      suffix: '%',
      controller: _pfContributionController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'EPF contribution rate',
    ),
    CalculatorFormField(
      label: 'Professional Tax',
      prefix: '₹',
      controller: _professionalTaxController,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: 'Monthly professional tax',
    ),
    CalculatorFormField(
      label: 'Include PF',
      controller: TextEditingController(),
      trailing: Switch(
        value: _isIncludingPF,
        onChanged: (value) => setState(() => _isIncludingPF = value),
      ),
      enabled: false,
      helperText: 'Employee Provident Fund',
    ),
    CalculatorFormField(
      label: 'Include ESIC',
      controller: TextEditingController(),
      trailing: Switch(
        value: _isIncludingESIC,
        onChanged: (value) => setState(() => _isIncludingESIC = value),
      ),
      enabled: false,
      helperText: 'Employee State Insurance',
    ),
    CalculatorFormField(
      label: 'Include Medical Insurance',
      controller: TextEditingController(),
      trailing: Switch(
        value: _isIncludingMediClaim,
        onChanged: (value) => setState(() => _isIncludingMediClaim = value),
      ),
      enabled: false,
      helperText: 'Group Medical Insurance',
    ),
  ];

  @override
  void calculate() {
    if (!_formKey.currentState!.validate()) return;

    // Parse input values
    final basicSalary = double.parse(_basicSalaryController.text);
    final hra = double.tryParse(_hraController.text) ?? 0;
    final da = double.tryParse(_daController.text) ?? 0;
    final lta = double.tryParse(_leaveTravelAllowanceController.text) ?? 0;
    final specialAllowance =
        double.tryParse(_specialAllowanceController.text) ?? 0;
    final variablePay = double.tryParse(_variablePayController.text) ?? 0;
    final overtimeHours = double.tryParse(_overtimeHoursController.text) ?? 0;
    final overtimeRate = double.tryParse(_overtimeRateController.text) ?? 0;
    final pfRate = double.tryParse(_pfContributionController.text) ?? 12;
    final professionalTax =
        double.tryParse(_professionalTaxController.text) ?? 200;

    // Calculate components
    final grossEarnings =
        basicSalary + hra + da + lta + specialAllowance + variablePay;
    final overtimePay = overtimeHours * overtimeRate;
    final totalEarnings = grossEarnings + overtimePay;

    // Calculate deductions
    double totalDeductions = professionalTax;
    double pfContribution = 0;
    double esicContribution = 0;
    double mediclaimPremium = 0;

    if (_isIncludingPF) {
      pfContribution = (basicSalary + da) * (pfRate / 100);
      totalDeductions += pfContribution;
    }

    if (_isIncludingESIC) {
      // ESIC is 0.75% of gross salary if applicable
      esicContribution = totalEarnings * 0.0075;
      totalDeductions += esicContribution;
    }

    if (_isIncludingMediClaim) {
      // Assuming a basic group medical insurance premium
      mediclaimPremium = 500; // Standard monthly premium
      totalDeductions += mediclaimPremium;
    }

    final netSalary = totalEarnings - totalDeductions;
    final annualCTC = totalEarnings * 12;

    // Calculate employer contributions for CTC
    double employerPF = _isIncludingPF ? pfContribution : 0;
    double employerESIC = _isIncludingESIC
        ? (totalEarnings * 0.0325)
        : 0; // 3.25% employer contribution
    double gratuityProvision =
        (basicSalary + da) * 0.0481; // 4.81% of (Basic + DA)

    final totalCTC =
        annualCTC + ((employerPF + employerESIC + gratuityProvision) * 12);

    setState(() {
      _results = [
        CalculatorResult(label: 'Monthly Salary', value: 0, isSection: true),
        CalculatorResult(
          label: 'Gross Earnings',
          value: grossEarnings,
          description: 'Total monthly earnings before deductions',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Overtime Pay',
          value: overtimePay,
          description: 'Additional earnings from overtime',
        ),
        CalculatorResult(
          label: 'Total Earnings',
          value: totalEarnings,
          description: 'Gross earnings + overtime',
          highlight: true,
        ),
        CalculatorResult(label: 'Deductions', value: 0, isSection: true),
        if (_isIncludingPF)
          CalculatorResult(
            label: 'PF Contribution',
            value: pfContribution,
            description: 'Employee contribution to EPF',
          ),
        if (_isIncludingESIC)
          CalculatorResult(
            label: 'ESIC',
            value: esicContribution,
            description: 'Employee State Insurance contribution',
          ),
        if (_isIncludingMediClaim)
          CalculatorResult(
            label: 'Medical Insurance',
            value: mediclaimPremium,
            description: 'Group insurance premium',
          ),
        CalculatorResult(
          label: 'Professional Tax',
          value: professionalTax,
          description: 'State professional tax',
        ),
        CalculatorResult(
          label: 'Total Deductions',
          value: totalDeductions,
          description: 'Sum of all deductions',
          highlight: true,
        ),
        CalculatorResult(
          label: 'Take Home Salary',
          value: netSalary,
          description: 'Net monthly salary',
          highlight: true,
        ),
        CalculatorResult(label: 'Annual Package', value: 0, isSection: true),
        CalculatorResult(
          label: 'Annual Gross',
          value: annualCTC,
          description: 'Yearly gross earnings',
        ),
        CalculatorResult(
          label: 'Employer Contributions',
          value: 0,
          isSection: true,
        ),
        if (_isIncludingPF)
          CalculatorResult(
            label: 'Employer PF',
            value: employerPF * 12,
            description: 'Yearly employer EPF contribution',
          ),
        if (_isIncludingESIC)
          CalculatorResult(
            label: 'Employer ESIC',
            value: employerESIC * 12,
            description: 'Yearly employer ESIC contribution',
          ),
        CalculatorResult(
          label: 'Gratuity Provision',
          value: gratuityProvision * 12,
          description: 'Yearly gratuity provision',
        ),
        CalculatorResult(
          label: 'Cost to Company (CTC)',
          value: totalCTC,
          description: 'Total annual cost to company',
          highlight: true,
        ),
        CalculatorResult(label: 'Monthly Analysis', value: 0, isSection: true),
        CalculatorResult(
          label: 'Basic to Gross Ratio',
          value: (basicSalary / grossEarnings) * 100,
          description: 'Basic salary as % of gross',
          isPercentage: true,
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Deductions to Gross',
          value: (totalDeductions / grossEarnings) * 100,
          description: 'Deductions as % of gross',
          isPercentage: true,
          isCurrency: false,
        ),
        CalculatorResult(
          label: 'Take Home Ratio',
          value: (netSalary / grossEarnings) * 100,
          description: 'Net salary as % of gross',
          isPercentage: true,
          isCurrency: false,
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

    return CalculatorResultsCard(results: _results!);
  }
}
