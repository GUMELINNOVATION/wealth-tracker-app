// lib/data/models/expense.dart
import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 5) // Unique typeId
class Expense extends HiveObject {
  @HiveField(0)
  final double amount;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String category; // e.g., 'Rent', 'Groceries', 'Transport'

  Expense({
    required this.amount,
    required this.date,
    required this.description,
    required this.category,
  });
}