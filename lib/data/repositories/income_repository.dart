// lib/data/repositories/income_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/income.dart';

class IncomeRepository {
  final HiveService _hiveService;
  static const String _incomeBox = 'incomeBox';

  IncomeRepository(this._hiveService);

  Future<void> addIncome(Income income) async {
    await _hiveService.add<Income>(_incomeBox, income);
  }

  Future<List<Income>> getAllIncome() async {
    return await _hiveService.getAll<Income>(_incomeBox);
  }

  Future<List<Income>> getIncomeForMonth(DateTime month) async {
    final allIncome = await getAllIncome();
    return allIncome.where((income) =>
        income.date.year == month.year && income.date.month == month.month).toList();
  }

  Future<void> updateIncome(dynamic key, Income income) async {
    final box = await _hiveService.openBox<Income>(_incomeBox);
    await box.put(key, income);
  }

  Future<void> deleteIncome(dynamic key) async {
    final box = await _hiveService.openBox<Income>(_incomeBox);
    await box.delete(key);
  }
}
