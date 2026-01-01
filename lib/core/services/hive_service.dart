// lib/core/services/hive_service.dart
import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  Future<Box<T>> openBox<T>(String boxName) async {
    return await Hive.openBox<T>(boxName);
  }

  Future<void> add<T>(String boxName, T item) async {
    final box = await openBox<T>(boxName);
    await box.add(item);
  }

  Future<T?> get<T>(String boxName, dynamic key) async {
    final box = await openBox<T>(boxName);
    return box.get(key);
  }

  Future<List<T>> getAll<T>(String boxName) async {
    final box = await openBox<T>(boxName);
    return box.values.toList();
  }

  Future<void> put<T>(String boxName, dynamic key, T item) async {
    final box = await openBox<T>(boxName);
    await box.put(key, item);
  }

  Future<void> delete<T>(String boxName, dynamic key) async {
    final box = await openBox<T>(boxName);
    await box.delete(key);
  }
}
