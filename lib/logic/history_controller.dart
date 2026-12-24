import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/calculation_history_item.dart';

/// Persists completed calculations locally using `shared_preferences`.
class HistoryController extends ChangeNotifier {
  static const String _historyKey = 'calc_history_items';
  static const int _maxItems = 100;

  final List<CalculationHistoryItem> _items = [];
  SharedPreferences? _prefs;

  List<CalculationHistoryItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  /// Loads saved history entries (newest first).
  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final rawList = _prefs?.getStringList(_historyKey) ?? const [];
      _items
        ..clear()
        ..addAll(
          rawList.map((entry) {
            final decoded = jsonDecode(entry) as Map<String, dynamic>;
            return CalculationHistoryItem.fromJson(decoded);
          }),
        );
      notifyListeners();
    } on Object {
      // Leave history empty if stored JSON is corrupted or unavailable.
    }
  }

  /// Prepends a completed calculation and saves to local storage.
  Future<void> addEntry({
    required String expression,
    required String result,
  }) async {
    final cleanedExpr = expression.trim();
    if (cleanedExpr.isEmpty || result.isEmpty || result == 'Error') return;

    final item = CalculationHistoryItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      expression: cleanedExpr,
      result: result,
      timestamp: DateTime.now(),
    );

    _items.insert(0, item);
    if (_items.length > _maxItems) {
      _items.removeRange(_maxItems, _items.length);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> clearAll() async {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      final encoded = _items.map((e) => jsonEncode(e.toJson())).toList();
      await _prefs?.setStringList(_historyKey, encoded);
    } on Object {
      // Ignore persistence failures gracefully.
    }
  }
}
