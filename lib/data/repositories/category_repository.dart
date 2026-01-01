// lib/data/repositories/category_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/category.dart';

class CategoryRepository {
  final HiveService _hiveService;
  static const String _categoryBox = 'categoryBox';
  static const List<String> _defaultCategories = [
    'Rent', 'Groceries', 'Utilities', 'Transport', 'Entertainment',
    'Food', 'Shopping', 'Health', 'Education', 'Salary', 'Investment'
  ];

  CategoryRepository(this._hiveService);

  Future<void> initializeDefaultCategories() async {
    final box = await _hiveService.openBox<Category>(_categoryBox);
    if (box.isEmpty) {
      for (var categoryName in _defaultCategories) {
        await box.add(Category(name: categoryName, isDefault: true));
      }
    }
  }

  Future<void> addCategory(Category category) async {
    await _hiveService.add<Category>(_categoryBox, category);
  }

  Future<List<Category>> getAllCategories() async {
    return await _hiveService.getAll<Category>(_categoryBox);
  }

  Future<void> deleteCategory(dynamic key) async {
    final box = await _hiveService.openBox<Category>(_categoryBox);
    await box.delete(key);
  }
}
