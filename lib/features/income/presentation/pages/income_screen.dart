import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/income.dart';
import 'package:wealth_tracker/main.dart'; // To access incomeRepository
import 'package:wealth_tracker/features/income/presentation/pages/add_edit_income_screen.dart';

class IncomeScreen extends StatefulWidget {
  const IncomeScreen({super.key});

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> {
  List<Income> _incomeList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadIncome();
  }

  Future<void> _loadIncome() async {
    setState(() {
      _isLoading = true;
    });
    final incomes = await incomeRepository.getAllIncome();
    setState(() {
      _incomeList = incomes;
      _isLoading = false;
    });
  }

  Future<void> _navigateToAddEditIncome({Income? income}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditIncomeScreen(income: income)),
    );
    if (result == true) {
      _loadIncome(); // Refresh the list if an income was added or edited
    }
  }

  Future<void> _deleteIncome(Income income) async {
    // Show confirmation dialog
    final bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Income'),
        content: const Text('Are you sure you want to delete this income entry?'),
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
      await incomeRepository.deleteIncome(income.key);
      await incomeSummaryRepository.calculateAndSaveMonthlySummary(income.date); // Recalculate summary
      _loadIncome(); // Refresh the list after deletion
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Income'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _incomeList.isEmpty
              ? const Center(child: Text('No income entries yet. Add some!'))
              : ListView.builder(
                  itemCount: _incomeList.length,
                  itemBuilder: (context, index) {
                    final income = _incomeList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: ListTile(
                        title: Text(income.description),
                        subtitle: Text('${income.type} - ${DateFormat.yMMMd().format(income.date)}'),
                        trailing: Text(
                          NumberFormat.currency(locale: 'en_US', symbol: '\$').format(income.amount),
                          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                        onTap: () => _navigateToAddEditIncome(income: income), // Edit functionality
                        onLongPress: () => _deleteIncome(income), // Delete functionality
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEditIncome(), // Add new income functionality
        child: const Icon(Icons.add),
      ),
    );
  }
}
