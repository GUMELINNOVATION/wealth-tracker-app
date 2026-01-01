// lib/data/models/income.dart
import 'package:hive/hive.dart';

part 'income.g.dart';

@HiveType(typeId: 4) // Unique typeId
class Income extends HiveObject {
  @HiveField(0)
  final double amount;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String type; // e.g., 'Primary', 'Side', 'Recurring', 'One-time'

  @HiveField(4)
  final bool isRecurring;

  @HiveField(5)
  final String? frequency; // 'Monthly', 'Weekly', etc. (optional)

  Income({
    required this.amount,
    required this.date,
    required this.description,
    required this.type,
    this.isRecurring = false,
    this.frequency,
  });
}
