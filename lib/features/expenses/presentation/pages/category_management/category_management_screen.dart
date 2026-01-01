// lib/features/expenses/presentation/pages/category_management_screen.dart
import 'package:flutter/material.dart';
import 'package:wealth_tracker/data/models/category.dart';
import 'package:wealth_tracker/main.dart'; // To access categoryRepository

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() => _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  List<Category> _categories = [];
  bool _isLoading = true;
  final TextEditingController _newCategoryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
    });
    final fetchedCategories = await categoryRepository.getAllCategories();
    setState(() {
      _categories = fetchedCategories;
      _isLoading = false;
    });
  }

  Future<void> _addCategory() async {
    if (_newCategoryController.text.isNotEmpty) {
      final newCategory = Category(name: _newCategoryController.text.trim(), isDefault: false);
      await categoryRepository.addCategory(newCategory);
      _newCategoryController.clear();
      _loadCategories(); // Refresh list
    }
  }

  Future<void> _deleteCategory(Category category) async {
    final bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete the category "${category.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ?? false;

    if (confirmDelete) {
      await categoryRepository.deleteCategory(category.key);
      _loadCategories();
    }
  }

  @override
  void dispose() {
    _newCategoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Categories'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _newCategoryController,
                          decoration: const InputDecoration(
                            labelText: 'New Category Name',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16.0),
                      ElevatedButton(
                        onPressed: _addCategory,
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _categories.isEmpty
                      ? const Center(child: Text('No categories yet. Add some!'))
                      : ListView.builder(
                          itemCount: _categories.length,
                          itemBuilder: (context, index) {
                            final category = _categories[index];
                            return ListTile(
                              title: Text(category.name),
                              trailing: category.isDefault
                                  ? const Icon(Icons.lock) // Indicate default category
                                  : IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () => _deleteCategory(category),
                                    ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
