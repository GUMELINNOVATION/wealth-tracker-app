// lib/core/services/recurring_transaction_service.dart
import 'package:wealth_tracker/data/models/bill.dart';
import 'package:wealth_tracker/data/repositories/bill_repository.dart';
import 'package:wealth_tracker/data/repositories/income_repository.dart';

class RecurringTransactionService {
  final BillRepository _billRepository;
  final IncomeRepository _incomeRepository;

  RecurringTransactionService(this._billRepository, this._incomeRepository);

  Future<void> run() async {
    await _handleRecurringBills();
    await _handleRecurringIncomes();
  }

  Future<void> _handleRecurringBills() async {
    final allBills = await _billRepository.getAllBills();
    final today = DateTime.now();

    for (var bill in allBills) {
      if (bill.isRecurring && !bill.isPaid && bill.dueDate.isBefore(today)) {
        // This logic can be more sophisticated, e.g., checking if the due date for the *next* cycle is in the past.
        // For simplicity, if an unpaid recurring bill's due date is in the past, we create the next one.

        final newDueDate = _calculateNextDueDate(bill.dueDate, bill.frequency!);
        final newBill = Bill(
          name: bill.name,
          amount: bill.amount,
          dueDate: newDueDate,
          isRecurring: true,
          frequency: bill.frequency,
        );

        // Mark the old bill as processed in some way, or just create the new one
        await _billRepository.addBill(newBill);
        // We might want to mark the old one as "archived" or handle it differently.
        // For now, we'll just let it be. A more robust system would avoid duplicates.
      }
    }
  }

  Future<void> _handleRecurringIncomes() async {
    final allIncomes = await _incomeRepository.getAllIncome();
    final today = DateTime.now();

    // Similar logic can be applied to recurring incomes
    // ...
  }

  DateTime _calculateNextDueDate(DateTime currentDueDate, String frequency) {
    switch (frequency) {
      case 'Monthly':
        return DateTime(
          currentDueDate.year,
          currentDueDate.month + 1,
          currentDueDate.day,
        );
      case 'Weekly':
        return currentDueDate.add(const Duration(days: 7));
      case 'Bi-Weekly':
        return currentDueDate.add(const Duration(days: 14));
      case 'Quarterly':
        return DateTime(
          currentDueDate.year,
          currentDueDate.month + 3,
          currentDueDate.day,
        );
      case 'Annually':
        return DateTime(
          currentDueDate.year + 1,
          currentDueDate.month,
          currentDueDate.day,
        );
      default:
        return currentDueDate; // Or throw an error
    }
  }
}
