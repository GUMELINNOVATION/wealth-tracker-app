// lib/core/mock_data.dart
import '../../data/models/balance.dart';
import '../../data/models/income_summary.dart';
import '../../data/models/expense_summary.dart';
import '../../data/models/net_worth.dart';

final mockBalance = Balance(amount: 5432.10, date: DateTime.now());

final mockIncomeSummary = IncomeSummary(
  totalIncome: 3500.00,
  primaryIncome: 3000.00,
  sideIncome: 500.00,
  date: DateTime.now(),
);

final mockExpenseSummary = ExpenseSummary(
  totalExpenses: 2100.50,
  categoryExpenses: {
    'Rent': 1200.00,
    'Groceries': 300.50,
    'Transport': 150.00,
    'Utilities': 200.00,
    'Entertainment': 250.00,
  },
  date: DateTime.now(),
);

final mockNetWorth = NetWorth(
  totalAssets: 15000.00,
  totalLiabilities: 5000.00,
  netWorth: 10000.00,
  date: DateTime.now(),
);