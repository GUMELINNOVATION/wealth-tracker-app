import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/investment.dart';
import 'package:wealth_tracker/main.dart'; // To access investmentRepository
import 'package:wealth_tracker/features/savings/presentation/pages/add_edit_investment_screen.dart';

class InvestmentScreen extends StatefulWidget {
  const InvestmentScreen({super.key});

  @override
  State<InvestmentScreen> createState() => _InvestmentScreenState();
}

class _InvestmentScreenState extends State<InvestmentScreen> {
  List<Investment> _investmentList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInvestments();
  }

  Future<void> _loadInvestments() async {
    setState(() {
      _isLoading = true;
    });
    final investments = await investmentRepository.getAllInvestments();
    setState(() {
      _investmentList = investments;
      _isLoading = false;
    });
  }

  Future<void> _navigateToAddEditInvestment({Investment? investment}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditInvestmentScreen(investment: investment)),
    );
    if (result == true) {
      _loadInvestments(); // Refresh the list if an investment was added or edited
    }
  }

  Future<void> _deleteInvestment(Investment investment) async {
    final bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Investment'),
        content: const Text('Are you sure you want to delete this investment entry?'),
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
      await investmentRepository.deleteInvestment(investment.key);
      _loadInvestments(); // Refresh the list after deletion
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Savings & Investments'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _investmentList.isEmpty
              ? const Center(child: Text('No investments yet. Add some!'))
              : ListView.builder(
                  itemCount: _investmentList.length,
                  itemBuilder: (context, index) {
                    final investment = _investmentList[index];
                    final profitLossColor = investment.profitOrLoss >= 0 ? Colors.green : Colors.red;
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: ListTile(
                        title: Text(investment.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Type: ${investment.type}'),
                            Text('Contributed: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(investment.contributedAmount)}'),
                            Text('Current Value: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(investment.currentValue)}'),
                            Text(
                              'P/L: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(investment.profitOrLoss)}',
                              style: TextStyle(color: profitLossColor, fontWeight: FontWeight.bold),
                            ),
                            Text('Last Updated: ${DateFormat.yMMMd().format(investment.lastUpdated)}'),
                          ],
                        ),
                        onTap: () => _navigateToAddEditInvestment(investment: investment),
                        onLongPress: () => _deleteInvestment(investment),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEditInvestment(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
