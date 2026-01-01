// lib/data/repositories/investment_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/investment.dart';

class InvestmentRepository {
  final HiveService _hiveService;
  static const String _investmentBox = 'investmentBox';

  InvestmentRepository(this._hiveService);

  Future<void> addInvestment(Investment investment) async {
    await _hiveService.add<Investment>(_investmentBox, investment);
  }

  Future<List<Investment>> getAllInvestments() async {
    return await _hiveService.getAll<Investment>(_investmentBox);
  }

  Future<void> updateInvestment(dynamic key, Investment investment) async {
    final box = await _hiveService.openBox<Investment>(_investmentBox);
    await box.put(key, investment);
  }

  Future<void> deleteInvestment(dynamic key) async {
    final box = await _hiveService.openBox<Investment>(_investmentBox);
    await box.delete(key);
  }
}
