// lib/data/models/expense_summary.dart
import 'package:hive/hive.dart';

part 'expense_summary.g.dart';

@HiveType(typeId: 2)
class ExpenseSummary extends HiveObject {
  @HiveField(0)
  final double totalExpenses;

  @HiveField(1)
  final Map<String, double> categoryExpenses; // e.g., {'Groceries': 150.0}

  @HiveField(2)
  final DateTime date; // For which month/year this summary belongs

  ExpenseSummary({
    required this.totalExpenses,
    required this.categoryExpenses,
    required this.date,
  });
}
