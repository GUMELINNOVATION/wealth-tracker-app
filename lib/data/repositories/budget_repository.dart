// lib/data/repositories/budget_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/budget.dart';

class BudgetRepository {
  final HiveService _hiveService;
  static const String _budgetBox = 'budgetBox';

  BudgetRepository(this._hiveService);

  Future<void> saveBudget(Budget budget) async {
    final key =
        '${budget.category}-${budget.monthYear.year}-${budget.monthYear.month}';
    await _hiveService.put<Budget>(_budgetBox, key, budget);
  }

  Future<Budget?> getBudgetForCategoryAndMonth(
    String category,
    DateTime monthYear,
  ) async {
    final key = '$category-${monthYear.year}-${monthYear.month}';
    return await _hiveService.get<Budget>(_budgetBox, key);
  }

  Future<List<Budget>> getBudgetsForMonth(DateTime monthYear) async {
    final allBudgets = await _hiveService.getAll<Budget>(_budgetBox);
    return allBudgets
        .where(
          (budget) =>
              budget.monthYear.year == monthYear.year &&
              budget.monthYear.month == monthYear.month,
        )
        .toList();
  }

  Future<void> deleteBudget(String category, DateTime monthYear) async {
    final key = '$category-${monthYear.year}-${monthYear.month}';
    await _hiveService.delete(_budgetBox, key);
  }
}
