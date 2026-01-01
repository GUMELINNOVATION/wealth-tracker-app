// lib/features/expenses/presentation/pages/category_management/budget_management_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/category.dart';
import 'package:wealth_tracker/data/models/budget.dart';
import 'package:wealth_tracker/main.dart'; // To access categoryRepository and budgetRepository

class BudgetManagementScreen extends StatefulWidget {
  const BudgetManagementScreen({super.key});

  @override
  State<BudgetManagementScreen> createState() => _BudgetManagementScreenState();
}

class _BudgetManagementScreenState extends State<BudgetManagementScreen> {
  List<Category> _categories = [];
  Map<String, Budget?> _categoryBudgets = {}; // Map category name to its budget
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBudgets();
  }

  Future<void> _loadBudgets() async {
    setState(() {
      _isLoading = true;
    });
    final fetchedCategories = await categoryRepository.getAllCategories();
    _categories = fetchedCategories;

    final Map<String, Budget?> currentMonthBudgets = {};
    final now = DateTime.now();
    final currentMonthYear = DateTime(now.year, now.month, 1);

    for (var category in _categories) {
      final budget = await budgetRepository.getBudgetForCategoryAndMonth(
        category.name,
        currentMonthYear,
      );
      currentMonthBudgets[category.name] = budget;
    }

    setState(() {
      _categoryBudgets = currentMonthBudgets;
      _isLoading = false;
    });
  }

  Future<void> _showAddEditBudgetDialog(
    Category category,
    Budget? existingBudget,
  ) async {
    final TextEditingController amountController = TextEditingController(
      text: existingBudget?.amount.toStringAsFixed(2) ?? '',
    );
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '${existingBudget == null ? 'Set' : 'Edit'} Budget for ${category.name}',
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Budget Amount',
              prefixText: '\$',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter an amount';
              }
              if (double.tryParse(value) == null) {
                return 'Please enter a valid number';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final amount = double.parse(amountController.text);
                final now = DateTime.now();
                final budgetMonthYear = DateTime(now.year, now.month, 1);
                final newBudget = Budget(
                  category: category.name,
                  amount: amount,
                  monthYear: budgetMonthYear,
                );
                await budgetRepository.saveBudget(newBudget);
                _loadBudgets(); // Refresh the list
                Navigator.pop(context);
              }
            },
            child: Text(
              existingBudget == null ? 'Set Budget' : 'Update Budget',
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // _newCategoryController.dispose(); // This controller is not part of this widget. Remove it.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Budgets')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _categories.isEmpty
          ? const Center(child: Text('No categories to manage budgets for.'))
          : ListView.builder(
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final budget = _categoryBudgets[category.name];
                final budgetAmount = budget?.amount ?? 0.0;
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: ListTile(
                    title: Text(category.name),
                    subtitle: Text(
                      'Budget: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(budgetAmount)}',
                    ),
                    trailing: ElevatedButton(
                      onPressed: () =>
                          _showAddEditBudgetDialog(category, budget),
                      child: Text(
                        budget == null ? 'Set Budget' : 'Edit Budget',
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
