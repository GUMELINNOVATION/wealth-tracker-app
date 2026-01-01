// lib/data/repositories/balance_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/balance.dart';

class BalanceRepository {
  final HiveService _hiveService;
  static const String _balanceBox = 'balanceBox';

  BalanceRepository(this._hiveService);

  Future<void> saveBalance(Balance balance) async {
    await _hiveService.add<Balance>(_balanceBox, balance);
  }

  Future<Balance?> getLatestBalance() async {
    final balances = await _hiveService.getAll<Balance>(_balanceBox);
    if (balances.isEmpty) return null;
    balances.sort((a, b) => b.date.compareTo(a.date)); // Sort by date descending
    return balances.first;
  }
}
