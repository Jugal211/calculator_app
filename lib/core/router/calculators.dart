import 'package:go_router/go_router.dart';
import 'package:calculator_app/features/calculators/post_office_mis_calculator.dart';

final calculatorRoutes = [
  GoRoute(
    path: '/calculators/po-mis',
    builder: (context, state) => const PostOfficeMISCalculator(),
  ),
];
