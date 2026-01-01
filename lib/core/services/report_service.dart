// lib/core/services/report_service.dart
import 'package:wealth_tracker/data/models/income_summary.dart';
import 'package:wealth_tracker/data/models/expense_summary.dart';
import 'package:wealth_tracker/data/models/net_worth.dart';
import 'package:wealth_tracker/data/repositories/income_summary_repository.dart';
import 'package:wealth_tracker/data/repositories/expense_summary_repository.dart';
import 'package:wealth_tracker/data/repositories/net_worth_repository.dart';

class ReportService {
  final IncomeSummaryRepository _incomeSummaryRepository;
  final ExpenseSummaryRepository _expenseSummaryRepository;
  final NetWorthRepository _netWorthRepository;

  ReportService(
    this._incomeSummaryRepository,
    this._expenseSummaryRepository,
    this._netWorthRepository,
  );

  Future<Map<String, dynamic>> generateMonthlyReport(DateTime month) async {
    final incomeSummary = await _incomeSummaryRepository.getIncomeSummaryForMonth(month);
    final expenseSummary = await _expenseSummaryRepository.getExpenseSummaryForMonth(month);
    final netWorth = await _netWorthRepository.getLatestNetWorth(); // For simplicity, we get the latest

    return {
      'month': month,
      'incomeSummary': incomeSummary,
      'expenseSummary': expenseSummary,
      'netWorth': netWorth,
    };
  }

  Future<Map<String, dynamic>> generateYearlyReport(int year) async {
    // For a yearly report, you'd typically iterate through each month of the year
    // and aggregate the data. For simplicity here, we'll just show the concept.
    
    List<IncomeSummary> monthlyIncomes = [];
    List<ExpenseSummary> monthlyExpenses = [];
    List<NetWorth> netWorthSnapshots = []; // You might want to get snapshots throughout the year

    for (int month = 1; month <= 12; month++) {
      final date = DateTime(year, month);
      final income = await _incomeSummaryRepository.getIncomeSummaryForMonth(date);
      if (income != null) monthlyIncomes.add(income);
      
      final expense = await _expenseSummaryRepository.getExpenseSummaryForMonth(date);
      if (expense != null) monthlyExpenses.add(expense);
    }
    
    // For net worth, you might get all net worth entries for the year.
    final allNetWorths = await _netWorthRepository.getAll();
    netWorthSnapshots = allNetWorths.where((nw) => nw.date.year == year).toList();

    return {
      'year': year,
      'monthlyIncomes': monthlyIncomes,
      'monthlyExpenses': monthlyExpenses,
      'netWorthSnapshots': netWorthSnapshots,
    };
  }
}
