import 'package:flutter_riverpod/flutter_riverpod.dart';

final comparisonProvider =
    StateNotifierProvider<
      ComparisonNotifier,
      Map<String, List<Map<String, dynamic>>>
    >((ref) {
      return ComparisonNotifier();
    });

class ComparisonNotifier
    extends StateNotifier<Map<String, List<Map<String, dynamic>>>> {
  ComparisonNotifier() : super({});

  void saveResult(String calculatorId, Map<String, dynamic> result) {
    final currentResults = state[calculatorId] ?? [];
    state = {
      ...state,
      calculatorId: [...currentResults, result],
    };
  }

  void clearResults(String calculatorId) {
    final newState = Map<String, List<Map<String, dynamic>>>.from(state);
    newState.remove(calculatorId);
    state = newState;
  }

  List<Map<String, dynamic>> getResults(String calculatorId) {
    return state[calculatorId] ?? [];
  }

  bool hasResults(String calculatorId) {
    return state.containsKey(calculatorId) && state[calculatorId]!.isNotEmpty;
  }
}
