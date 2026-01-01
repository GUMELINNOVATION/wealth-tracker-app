// lib/data/models/income_summary.dart
import 'package:hive/hive.dart';

part 'income_summary.g.dart';

@HiveType(typeId: 1)
class IncomeSummary extends HiveObject {
  @HiveField(0)
  final double totalIncome;

  @HiveField(1)
  final double primaryIncome;

  @HiveField(2)
  final double sideIncome;

  @HiveField(3)
  final DateTime date; // For which month/year this summary belongs

  IncomeSummary({
    required this.totalIncome,
    required this.primaryIncome,
    required this.sideIncome,
    required this.date,
  });
}