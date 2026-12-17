import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteProvider extends ChangeNotifier {
  final Set<String> _favorites = {};

  FavoriteProvider() {
    _loadFromPrefs();
  }

  Set<String> get favorites => _favorites;
  int get count => _favorites.length;

  bool isFavorite(String name) => _favorites.contains(name);

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith('favorite_') && (prefs.getBool(key) ?? false)) {
        _favorites.add(key.replaceFirst('favorite_', ''));
      }
    }
    notifyListeners();
  }

  void toggle(String name) {
    if (_favorites.contains(name)) {
      _favorites.remove(name);
    } else {
      _favorites.add(name);
    }
    notifyListeners();
  }

  Future<void> clearFavorites() async {
    _favorites.clear();
    final prefs = await SharedPreferences.getInstance();
    final keys =
        prefs.getKeys().where((key) => key.startsWith('favorite_')).toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
    notifyListeners();
  }
}