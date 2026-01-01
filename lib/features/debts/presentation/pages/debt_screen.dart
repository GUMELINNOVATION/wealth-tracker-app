import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/debt.dart';
import 'package:wealth_tracker/main.dart'; // To access debtRepository
import 'package:wealth_tracker/features/debts/presentation/pages/add_edit_debt_screen.dart';

class DebtScreen extends StatefulWidget {
  const DebtScreen({super.key});

  @override
  State<DebtScreen> createState() => _DebtScreenState();
}

class _DebtScreenState extends State<DebtScreen> {
  List<Debt> _debtList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDebts();
  }

  Future<void> _loadDebts() async {
    setState(() {
      _isLoading = true;
    });
    final debts = await debtRepository.getAllDebts();
    setState(() {
      _debtList = debts;
      _isLoading = false;
    });
  }

  Future<void> _navigateToAddEditDebt({Debt? debt}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditDebtScreen(debt: debt)),
    );
    if (result == true) {
      _loadDebts(); // Refresh the list if a debt was added or edited
    }
  }

  Future<void> _deleteDebt(Debt debt) async {
    final bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Debt'),
        content: const Text('Are you sure you want to delete this debt entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ?? false;

    if (confirmDelete) {
      await debtRepository.deleteDebt(debt.key);
      _loadDebts(); // Refresh the list after deletion
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Debts & Loans'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _debtList.isEmpty
              ? const Center(child: Text('No debt entries yet. Add some!'))
              : ListView.builder(
                  itemCount: _debtList.length,
                  itemBuilder: (context, index) {
                    final debt = _debtList[index];
                    final paidPercentage = debt.amount > 0 ? (debt.amount - debt.remainingBalance) / debt.amount : 0.0;
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: ListTile(
                        title: Text(debt.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Type: ${debt.type}'),
                            Text('Amount: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(debt.amount)}'),
                            Text('Remaining: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(debt.remainingBalance)}'),
                            Text('Monthly Payment: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(debt.monthlyPayment)}'),
                            Text('Due: ${DateFormat.yMMMd().format(debt.dueDate)}'),
                            LinearProgressIndicator(value: paidPercentage),
                            Text('${(paidPercentage * 100).toStringAsFixed(0)}% Paid'),
                          ],
                        ),
                        onTap: () => _navigateToAddEditDebt(debt: debt),
                        onLongPress: () => _deleteDebt(debt),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEditDebt(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
