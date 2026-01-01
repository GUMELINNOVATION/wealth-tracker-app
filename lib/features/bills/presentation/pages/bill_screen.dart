import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/bill.dart';
import 'package:wealth_tracker/main.dart'; // To access billRepository
import 'package:wealth_tracker/features/bills/presentation/pages/add_edit_bill_screen.dart';

class BillScreen extends StatefulWidget {
  const BillScreen({super.key});

  @override
  State<BillScreen> createState() => _BillScreenState();
}

class _BillScreenState extends State<BillScreen> {
  List<Bill> _billList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBills();
  }

  Future<void> _loadBills() async {
    setState(() {
      _isLoading = true;
    });
    final bills = await billRepository.getAllBills();
    setState(() {
      _billList = bills;
      _isLoading = false;
    });
  }

  Future<void> _navigateToAddEditBill({Bill? bill}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditBillScreen(bill: bill)),
    );
    if (result == true) {
      _loadBills(); // Refresh the list if a bill was added or edited
    }
  }

  Future<void> _deleteBill(Bill bill) async {
    final bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Bill'),
        content: const Text('Are you sure you want to delete this bill entry?'),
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
      await billRepository.deleteBill(bill.key);
      _loadBills(); // Refresh the list after deletion
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bills'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _billList.isEmpty
              ? const Center(child: Text('No bills yet. Add some!'))
              : ListView.builder(
                  itemCount: _billList.length,
                  itemBuilder: (context, index) {
                    final bill = _billList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: ListTile(
                        title: Text(bill.name),
                        subtitle: Text('Due: ${DateFormat.yMMMd().format(bill.dueDate)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              NumberFormat.currency(locale: 'en_US', symbol: '\$').format(bill.amount),
                              style: TextStyle(
                                color: bill.isPaid ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Checkbox(
                              value: bill.isPaid,
                              onChanged: (bool? value) async {
                                if (value != null) {
                                  bill.isPaid = value;
                                  // Update the bill in the repository
                                  await billRepository.updateBill(bill.key, bill);
                                  _loadBills(); // Refresh UI to reflect changes
                                }
                              },
                            ),
                          ],
                        ),
                        onTap: () => _navigateToAddEditBill(bill: bill),
                        onLongPress: () => _deleteBill(bill),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEditBill(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
