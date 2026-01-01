// lib/data/repositories/expense_summary_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/expense_summary.dart';
import 'package:wealth_tracker/data/repositories/expense_repository.dart';
import 'package:wealth_tracker/data/repositories/budget_repository.dart';

class ExpenseSummaryRepository {
  final HiveService _hiveService;
  final ExpenseRepository _expenseRepository;
  final BudgetRepository _budgetRepository;
  static const String _expenseSummaryBox = 'expenseSummaryBox';

  ExpenseSummaryRepository(
    this._hiveService,
    this._expenseRepository,
    this._budgetRepository,
  );

  Future<void> saveExpenseSummary(ExpenseSummary summary) async {
    final key = '${summary.date.year}-${summary.date.month}';
    await _hiveService.put<ExpenseSummary>(_expenseSummaryBox, key, summary);
  }

  Future<ExpenseSummary?> getExpenseSummaryForMonth(DateTime date) async {
    final key = '${date.year}-${date.month}';
    return await _hiveService.get<ExpenseSummary>(_expenseSummaryBox, key);
  }

  Future<void> calculateAndSaveMonthlySummary(DateTime month) async {
    final expensesInMonth = await _expenseRepository.getExpensesForMonth(month);

    double totalExpenses = 0.0;
    final Map<String, double> categoryExpenses = {};

    for (var expense in expensesInMonth) {
      totalExpenses += expense.amount;
      categoryExpenses.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    final summary = ExpenseSummary(
      totalExpenses: totalExpenses,
      categoryExpenses: categoryExpenses,
      date: DateTime(month.year, month.month, 1),
    );

    await saveExpenseSummary(summary);
  }

  Future<Map<String, double>> getMonthlyExpenseInsights(DateTime month) async {
    final expenseSummary = await getExpenseSummaryForMonth(month);
    final budgets = await _budgetRepository.getBudgetsForMonth(month);

    final Map<String, double> insights =
        {}; // Positive value: overspent, Negative value: underspent

    if (expenseSummary == null) {
      // If no expenses, and budgets exist, all are underspent by budget amount
      for (var budget in budgets) {
        insights[budget.category] = -budget.amount;
      }
      return insights;
    }

    // Compare expenses with budgets
    for (var budget in budgets) {
      final spent = expenseSummary.categoryExpenses[budget.category] ?? 0.0;
      insights[budget.category] = spent - budget.amount;
    }

    // Include categories with expenses but no budget (they are "overspent" by their full amount)
    expenseSummary.categoryExpenses.forEach((category, spent) {
      if (!budgets.any((budget) => budget.category == category)) {
        insights[category] =
            spent; // No budget, so entire amount is "overspent" against a zero budget
      }
    });

    return insights;
  }
}
