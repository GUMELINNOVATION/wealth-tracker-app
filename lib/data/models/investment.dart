// lib/data/models/investment.dart
import 'package:hive/hive.dart';

part 'investment.g.dart';

@HiveType(typeId: 10) // Unique typeId
class Investment extends HiveObject {
  @HiveField(0)
  final String name;
  @HiveField(1)
  final String type; // 'Savings', 'Emergency Fund', '401K', 'Stock', 'Crypto', etc.
  @HiveField(2)
  double contributedAmount; // Total amount contributed
  @HiveField(3)
  double currentValue;
  @HiveField(4)
  DateTime lastUpdated;
  @HiveField(5)
  final List<Contribution> contributions; // List of contribution records

  Investment({
    required this.name,
    required this.type,
    required this.contributedAmount,
    required this.currentValue,
    required this.lastUpdated,
    required this.contributions,
  });

  double get profitOrLoss => currentValue - contributedAmount;

  void addContribution(double amount, DateTime date) {
    if (amount > 0) {
      contributedAmount += amount;
      contributions.add(Contribution(amount: amount, date: date));
      lastUpdated = DateTime.now();
    }
  }

  // Method to update current value
  void updateCurrentValue(double newValue) {
    if (newValue >= 0) {
      currentValue = newValue;
      lastUpdated = DateTime.now();
    }
  }
}

@HiveType(typeId: 11) // Unique typeId for Contribution
class Contribution extends HiveObject {
  @HiveField(0)
  final double amount;
  @HiveField(1)
  final DateTime date;

  Contribution({required this.amount, required this.date});
}
