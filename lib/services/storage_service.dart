import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Minimal string storage, so tests can swap in an in-memory version.
abstract interface class KeyValueStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);
}

/// [KeyValueStore] backed by SharedPreferences.
class PreferencesStore implements KeyValueStore {
  PreferencesStore([SharedPreferencesAsync? preferences])
      : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read(String key) => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) =>
      _preferences.setString(key, value);
}

/// Loads and saves a list of objects as one JSON string.
class JsonListStorage {
  JsonListStorage(this._store, this._key);

  final KeyValueStore _store;
  final String _key;
  Future<void> _pending = Future<void>.value();

  /// Completes when every save requested so far has finished.
  Future<void> get pending => _pending;

  /// Damaged entries are skipped so bad data can never crash the app.
  Future<List<T>> load<T>(
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final items = <T>[];
    try {
      final raw = await _store.read(_key);
      if (raw == null) return items;
      for (final entry in jsonDecode(raw) as List<dynamic>) {
        try {
          items.add(fromJson(entry as Map<String, dynamic>));
        } catch (error) {
          debugPrint('Skipped a damaged entry in $_key: $error');
        }
      }
    } catch (error) {
      debugPrint('Could not load $_key: $error');
    }
    return items;
  }

  /// Writes are queued so an older save can never overwrite a newer one.
  Future<void> save(List<Map<String, dynamic>> items) {
    final encoded = jsonEncode(items);
    return _pending = _pending.then((_) async {
      try {
        await _store.write(_key, encoded);
      } catch (error) {
        debugPrint('Could not save $_key: $error');
      }
    });
  }
}
