// lib/data/models/budget.dart
import 'package:hive/hive.dart';

part 'budget.g.dart';

@HiveType(typeId: 7) // Unique typeId
class Budget extends HiveObject {
  @HiveField(0)
  final String category;
  @HiveField(1)
  final double amount;
  @HiveField(2)
  final DateTime monthYear; // Represents the month and year for this budget

  Budget({
    required this.category,
    required this.amount,
    required this.monthYear,
  });
}
