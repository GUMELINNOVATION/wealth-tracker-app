// lib/features/expenses/presentation/pages/category_budget_screen.dart
import 'package:flutter/material.dart';
import 'package:wealth_tracker/features/expenses/presentation/pages/category_management/category_management_screen.dart';
import 'package:wealth_tracker/features/expenses/presentation/pages/category_management/budget_management_screen.dart';

class CategoryBudgetScreen extends StatelessWidget {
  const CategoryBudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories & Budgets'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CategoryManagementScreen()),
                );
              },
              child: const Text('Manage Categories'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const BudgetManagementScreen()),
                );
              },
              child: const Text('Manage Budgets'),
            ),
          ],
        ),
      ),
    );
  }
}
