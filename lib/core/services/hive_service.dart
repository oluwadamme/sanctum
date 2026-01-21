import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Generic Hive service that stores/retrieves any JSON-serializable model.
class HiveService {
  static const String _boxName = 'sanctum_storage';
  static Box<String>? _box;
  static bool _initialized = false;

  HiveService();

  /// Initialize Hive and open the storage box.
  static Future<void> init() async {
    if (_initialized) return;

    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
    _initialized = true;
  }

  /// Save any model as JSON.
  Future<void> save<T>(
    String key,
    T data,
    Map<String, dynamic> Function(T) toJson,
  ) async {
    final jsonString = jsonEncode(toJson(data));
    await _box!.put(key, jsonString);
  }

  /// Load a model from JSON.
  T? load<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final jsonString = _box?.get(key);
    if (jsonString == null) return null;
    return fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }

  /// Save a list of models as JSON.
  Future<void> saveList<T>(
    String key,
    List<T> data,
    Map<String, dynamic> Function(T) toJson,
  ) async {
    final jsonString = jsonEncode(data.map(toJson).toList());
    await _box!.put(key, jsonString);
  }

  /// Load a list of models from JSON.
  List<T> loadList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final jsonString = _box?.get(key);
    if (jsonString == null) return [];
    final list = jsonDecode(jsonString) as List;
    return list
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Delete a key from storage.
  Future<void> delete(String key) async {
    await _box?.delete(key);
  }

  /// Check if a key exists.
  bool containsKey(String key) {
    return _box?.containsKey(key) ?? false;
  }

  /// Clear all storage.
  Future<void> clear() async {
    await _box?.clear();
  }
}

/// Provider for HiveService.
final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService();
});
