// lib/data/repositories/debt_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/debt.dart';

class DebtRepository {
  final HiveService _hiveService;
  static const String _debtBox = 'debtBox';

  DebtRepository(this._hiveService);

  Future<void> addDebt(Debt debt) async {
    await _hiveService.add<Debt>(_debtBox, debt);
  }

  Future<List<Debt>> getAllDebts() async {
    return await _hiveService.getAll<Debt>(_debtBox);
  }

  Future<void> updateDebt(dynamic key, Debt debt) async {
    final box = await _hiveService.openBox<Debt>(_debtBox);
    await box.put(key, debt);
  }

  Future<void> deleteDebt(dynamic key) async {
    final box = await _hiveService.openBox<Debt>(_debtBox);
    await box.delete(key);
  }
}
