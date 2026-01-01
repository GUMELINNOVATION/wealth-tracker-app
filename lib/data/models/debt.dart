// lib/data/models/debt.dart
import 'package:hive/hive.dart';

part 'debt.g.dart';

@HiveType(typeId: 8) // Unique typeId
class Debt extends HiveObject {
  @HiveField(0)
  final String name;
  @HiveField(1)
  final double amount; // Initial borrowed amount
  @HiveField(2)
  final double interestRate; // Annual percentage rate
  @HiveField(3)
  final double monthlyPayment;
  @HiveField(4)
  final DateTime dueDate; // Next payment due date
  @HiveField(5)
  final DateTime startDate;
  @HiveField(6)
  double remainingBalance; // Can change over time
  @HiveField(7)
  final String type; // 'Loan', 'Credit Card'

  Debt({
    required this.name,
    required this.amount,
    required this.interestRate,
    required this.monthlyPayment,
    required this.dueDate,
    required this.startDate,
    required this.remainingBalance,
    required this.type,
  });

  // Method to update remaining balance (e.g., after a payment)
  void makePayment(double paymentAmount) {
    if (paymentAmount > 0) {
      remainingBalance -= paymentAmount;
      if (remainingBalance < 0) remainingBalance = 0;
    }
  }
}
