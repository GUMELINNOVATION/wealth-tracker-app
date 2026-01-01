// lib/data/repositories/expense_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/expense.dart';

class ExpenseRepository {
  final HiveService _hiveService;
  static const String _expenseBox = 'expenseBox';

  ExpenseRepository(this._hiveService);

  Future<void> addExpense(Expense expense) async {
    await _hiveService.add<Expense>(_expenseBox, expense);
  }

  Future<List<Expense>> getAllExpenses() async {
    return await _hiveService.getAll<Expense>(_expenseBox);
  }

  Future<List<Expense>> getExpensesForMonth(DateTime month) async {
    final allExpenses = await getAllExpenses();
    return allExpenses.where((expense) =>
        expense.date.year == month.year && expense.date.month == month.month).toList();
  }

  Future<void> updateExpense(dynamic key, Expense expense) async {
    final box = await _hiveService.openBox<Expense>(_expenseBox);
    await box.put(key, expense);
  }

  Future<void> deleteExpense(dynamic key) async {
    final box = await _hiveService.openBox<Expense>(_expenseBox);
    await box.delete(key);
  }
}
