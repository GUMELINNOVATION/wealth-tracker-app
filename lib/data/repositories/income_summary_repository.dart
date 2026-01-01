// lib/data/repositories/income_summary_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/income_summary.dart';
import 'package:wealth_tracker/data/repositories/income_repository.dart';

class IncomeSummaryRepository {
  final HiveService _hiveService;
  final IncomeRepository _incomeRepository;
  static const String _incomeSummaryBox = 'incomeSummaryBox';

  IncomeSummaryRepository(this._hiveService, this._incomeRepository);

  Future<void> saveIncomeSummary(IncomeSummary summary) async {
    final key = '${summary.date.year}-${summary.date.month}';
    await _hiveService.put<IncomeSummary>(_incomeSummaryBox, key, summary);
  }

  Future<IncomeSummary?> getIncomeSummaryForMonth(DateTime date) async {
    final key = '${date.year}-${date.month}';
    return await _hiveService.get<IncomeSummary>(_incomeSummaryBox, key);
  }

  Future<void> calculateAndSaveMonthlySummary(DateTime month) async {
    final incomesInMonth = await _incomeRepository.getIncomeForMonth(month);

    double totalIncome = 0.0;
    double primaryIncome = 0.0;
    double sideIncome = 0.0;

    for (var income in incomesInMonth) {
      totalIncome += income.amount;
      if (income.type == 'Primary') {
        primaryIncome += income.amount;
      } else if (income.type == 'Side') {
        sideIncome += income.amount;
      }
    }

    final summary = IncomeSummary(
      totalIncome: totalIncome,
      primaryIncome: primaryIncome,
      sideIncome: sideIncome,
      date: DateTime(month.year, month.month, 1),
    );

    await saveIncomeSummary(summary);
  }
}
