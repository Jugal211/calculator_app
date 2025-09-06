import 'package:go_router/go_router.dart';
import 'package:calculator_app/core/screens/main_screen.dart';
import 'package:calculator_app/features/calculators/sip_calculator.dart';
import 'package:calculator_app/features/calculators/emi_calculator.dart';
import 'package:calculator_app/features/calculators/fd_calculator.dart';
import 'package:calculator_app/features/calculators/lumpsum_calculator.dart';
import 'package:calculator_app/features/calculators/compound_interest_calculator.dart';
import 'package:calculator_app/features/calculators/simple_interest_calculator.dart';
import 'package:calculator_app/features/calculators/ppf_calculator.dart';
import 'package:calculator_app/features/calculators/rd_calculator.dart';
import 'package:calculator_app/features/calculators/swp_calculator.dart';
import 'package:calculator_app/features/calculators/mutual_fund_returns_calculator.dart';
import 'package:calculator_app/features/calculators/ssy_calculator.dart';
import 'package:calculator_app/features/calculators/nsc_calculator.dart';
import 'package:calculator_app/features/calculators/step_up_sip_calculator.dart';
import 'package:calculator_app/features/calculators/income_tax_calculator.dart';
import 'package:calculator_app/features/calculators/hra_calculator.dart';
import 'package:calculator_app/features/calculators/tds_calculator.dart';
import 'package:calculator_app/features/calculators/car_loan_calculator.dart';
import 'package:calculator_app/features/calculators/home_loan_calculator.dart';
import 'package:calculator_app/features/calculators/life_insurance_premium_calculator.dart';
import 'package:calculator_app/features/calculators/post_office_mis_calculator.dart';
import 'package:calculator_app/features/calculators/scss_calculator.dart';
import 'package:calculator_app/features/calculators/nsc_calculator.dart';
import 'package:calculator_app/features/calculators/kvp_calculator.dart';
import 'package:calculator_app/features/calculators/nps_calculator.dart';
import 'package:calculator_app/features/home/home_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainScreen(child: child),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        // Investment Calculators
        GoRoute(
          path: '/calculators/sip',
          builder: (context, state) => const SIPCalculator(),
        ),
        GoRoute(
          path: '/calculators/po-mis',
          builder: (context, state) => const PostOfficeMISCalculator(),
        ),
        GoRoute(
          path: '/calculators/scss',
          builder: (context, state) => const SCSSCalculator(),
        ),
        GoRoute(
          path: '/calculators/nsc',
          builder: (context, state) => const NSCCalculator(),
        ),
        GoRoute(
          path: '/calculators/kvp',
          builder: (context, state) => const KVPCalculator(),
        ),
        GoRoute(
          path: '/calculators/nps',
          builder: (context, state) => const NPSCalculator(),
        ),
        GoRoute(
          path: '/calculators/emi',
          builder: (context, state) => const EMICalculator(),
        ),
        GoRoute(
          path: '/calculators/fd',
          builder: (context, state) => const FDCalculator(),
        ),
        GoRoute(
          path: '/calculators/lumpsum',
          builder: (context, state) => const LumpsumCalculator(),
        ),
        GoRoute(
          path: '/calculators/compound-interest',
          builder: (context, state) => const CompoundInterestCalculator(),
        ),
        GoRoute(
          path: '/calculators/simple-interest',
          builder: (context, state) => const SimpleInterestCalculator(),
        ),
        GoRoute(
          path: '/calculators/ppf',
          builder: (context, state) => const PPFCalculator(),
        ),
        GoRoute(
          path: '/calculators/rd',
          builder: (context, state) => const RDCalculator(),
        ),
        GoRoute(
          path: '/calculators/swp',
          builder: (context, state) => const SWPCalculator(),
        ),
        GoRoute(
          path: '/calculators/mf',
          builder: (context, state) => const MutualFundReturnsCalculator(),
        ),
        GoRoute(
          path: '/calculators/ssy',
          builder: (context, state) => const SSYCalculator(),
        ),
        GoRoute(
          path: '/calculators/nsc',
          builder: (context, state) => const NSCCalculator(),
        ),
        GoRoute(
          path: '/calculators/step-up-sip',
          builder: (context, state) => const StepUpSIPCalculator(),
        ),
        GoRoute(
          path: '/calculators/income-tax',
          builder: (context, state) => const IncomeTaxCalculator(),
        ),
        GoRoute(
          path: '/calculators/hra',
          builder: (context, state) => const HRACalculator(),
        ),
        GoRoute(
          path: '/calculators/tds',
          builder: (context, state) => const TDSCalculator(),
        ),
        GoRoute(
          path: '/calculators/car-loan',
          builder: (context, state) => const CarLoanCalculator(),
        ),
        GoRoute(
          path: '/calculators/home-loan',
          builder: (context, state) => const HomeLoanCalculator(),
        ),
        GoRoute(
          path: '/calculators/life-insurance',
          builder: (context, state) => const LifeInsurancePremiumCalculator(),
        ),
        // Add more calculator routes here
        // Add more routes as we implement more calculators
      ],
    ),
  ],
);
