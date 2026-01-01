import 'package:wealth_tracker/features/expenses/presentation/pages/add_edit_expense_screen.dart';
import 'package:wealth_tracker/features/expenses/presentation/pages/category_budget_screen.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  List<Expense> _expenseList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    setState(() {
      _isLoading = true;
    });
    final expenses = await expenseRepository.getAllExpenses();
    setState(() {
      _expenseList = expenses;
      _isLoading = false;
    });
  }

  Future<void> _navigateToAddEditExpense({Expense? expense}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditExpenseScreen(expense: expense)),
    );
    if (result == true) {
      _loadExpenses(); // Refresh the list if an expense was added or edited
    }
  }

  Future<void> _deleteExpense(Expense expense) async {
    final bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('Are you sure you want to delete this expense entry?'),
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
      await expenseRepository.deleteExpense(expense.key);
      await expenseSummaryRepository.calculateAndSaveMonthlySummary(expense.date); // Recalculate summary
      _loadExpenses(); // Refresh the list after deletion
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.category),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CategoryBudgetScreen()),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _expenseList.isEmpty
              ? const Center(child: Text('No expense entries yet. Add some!'))
              : ListView.builder(
                  itemCount: _expenseList.length,
                  itemBuilder: (context, index) {
                    final expense = _expenseList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: ListTile(
                        title: Text(expense.description),
                        subtitle: Text('${expense.category} - ${DateFormat.yMMMd().format(expense.date)}'),
                        trailing: Text(
                          NumberFormat.currency(locale: 'en_US', symbol: '\$').format(expense.amount),
                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                        onTap: () => _navigateToAddEditExpense(expense: expense),
                        onLongPress: () => _deleteExpense(expense),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEditExpense(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
