import 'package:flutter/material.dart';
import 'package:shared_preferences.dart';
import '../models/calculator.dart';

class CalculatorProvider extends ChangeNotifier {
  final Set<String> _favorites = {};
  String _searchQuery = '';

  String get searchQuery => _searchQuery;
  bool isFavorite(String id) => _favorites.contains(id);

  void toggleFavorite(String id) {
    if (_favorites.contains(id)) {
      _favorites.remove(id);
    } else {
      _favorites.add(id);
    }
    _saveFavorites();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<Calculator> getFilteredCalculators() {
    if (_searchQuery.isEmpty) {
      return calculators;
    }

    return calculators.where((calc) {
      return calc.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          calc.description.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  List<Calculator> getFavoriteCalculators() {
    return calculators.where((calc) => _favorites.contains(calc.id)).toList();
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    _favorites.addAll(prefs.getStringList('favorites') ?? []);
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favorites.toList());
  }
}
