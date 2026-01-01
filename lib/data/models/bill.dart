// lib/data/models/bill.dart
import 'package:hive/hive.dart';

part 'bill.g.dart';

@HiveType(typeId: 9) // Unique typeId
class Bill extends HiveObject {
  @HiveField(0)
  final String name;
  @HiveField(1)
  final double amount;
  @HiveField(2)
  DateTime dueDate; // Can change if recurring
  @HiveField(3)
  bool isPaid; // Can change
  @HiveField(4)
  final bool isRecurring;
  @HiveField(5)
  final String? frequency; // 'Monthly', 'Weekly', etc. (optional)

  Bill({
    required this.name,
    required this.amount,
    required this.dueDate,
    this.isPaid = false,
    this.isRecurring = false,
    this.frequency,
  });

  // Method to mark bill as paid
  void markAsPaid() {
    isPaid = true;
  }

  // Method to update due date for recurring bills (e.g., to next month)
  void updateDueDateForNextCycle() {
    if (isRecurring) {
      if (frequency == 'Monthly') {
        dueDate = DateTime(dueDate.year, dueDate.month + 1, dueDate.day);
      }
      // Add more frequency logic here (e.g., Weekly, Annually)
    }
    isPaid = false; // Reset paid status for the new cycle
  }
}
