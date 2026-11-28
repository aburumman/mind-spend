import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Minimal key-value abstraction so tests can run purely in memory without
/// platform channels while production persists locally via SharedPreferences.
abstract interface class KeyValueStore {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
  Future<bool?> getBool(String key);
  Future<void> setBool(String key, bool value);
  Future<void> remove(String key);
  Future<void> clear();
}

/// Production [KeyValueStore] backed by `package:shared_preferences`.
class SharedPreferencesStore implements KeyValueStore {
  SharedPreferencesStore([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<bool?> getBool(String key) => _prefs.getBool(key);

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);

  @override
  Future<void> clear() => _prefs.clear();
}

/// Fast in-memory [KeyValueStore] for unit/widget tests and previews.
class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, Object> _data = <String, Object>{};

  @override
  Future<String?> getString(String key) async => _data[key] as String?;

  @override
  Future<void> setString(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<bool?> getBool(String key) async => _data[key] as bool?;

  @override
  Future<void> setBool(String key, bool value) async {
    _data[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _data.remove(key);
  }

  @override
  Future<void> clear() async {
    _data.clear();
  }
}

/// Typed JSON storage helper built on top of [KeyValueStore].
class LocalStorageService {
  const LocalStorageService(this._store);

  final KeyValueStore _store;

  Future<Map<String, Object?>?> readJsonMap(String key) async {
    final raw = await _store.getString(key);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map<Object?, Object?>) {
      return decoded.map(
        (Object? k, Object? v) => MapEntry<String, Object?>(k.toString(), v),
      );
    }
    return null;
  }

  Future<void> writeJsonMap(String key, Map<String, Object?> value) {
    return _store.setString(key, jsonEncode(value));
  }

  Future<List<Map<String, Object?>>> readJsonList(String key) async {
    final raw = await _store.getString(key);
    if (raw == null || raw.isEmpty) return <Map<String, Object?>>[];
    final decoded = jsonDecode(raw);
    if (decoded is! List<Object?>) return <Map<String, Object?>>[];
    return decoded
        .whereType<Map<Object?, Object?>>()
        .map(
          (Map<Object?, Object?> item) => item.map(
            (Object? k, Object? v) =>
                MapEntry<String, Object?>(k.toString(), v),
          ),
        )
        .toList();
  }

  Future<void> writeJsonList(String key, List<Map<String, Object?>> items) {
    return _store.setString(key, jsonEncode(items));
  }

  Future<String?> readString(String key) => _store.getString(key);

  Future<void> writeString(String key, String value) =>
      _store.setString(key, value);

  Future<bool> readBool(String key, {bool defaultValue = false}) async {
    return await _store.getBool(key) ?? defaultValue;
  }

  Future<void> writeBool(String key, bool value) => _store.setBool(key, value);

  Future<void> remove(String key) => _store.remove(key);

  Future<void> clearAll() => _store.clear();
}
