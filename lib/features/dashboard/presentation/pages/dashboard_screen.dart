import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/main.dart';
import 'package:wealth_tracker/data/models/balance.dart';
import 'package:wealth_tracker/data/models/income_summary.dart';
import 'package:wealth_tracker/data/models/expense_summary.dart';
import 'package:wealth_tracker/data/models/net_worth.dart';
import 'package:wealth_tracker/features/income/presentation/pages/income_screen.dart';
import 'package:wealth_tracker/features/expenses/presentation/pages/expense_screen.dart';
import 'package:wealth_tracker/features/debts/presentation/pages/debt_screen.dart';
import 'package:wealth_tracker/features/bills/presentation/pages/bill_screen.dart';
import 'package:wealth_tracker/features/savings/presentation/pages/investment_screen.dart';
import 'package:wealth_tracker/features/assets/presentation/pages/asset_screen.dart';
import 'package:wealth_tracker/features/notes/presentation/pages/note_screen.dart';
import 'package:wealth_tracker/features/reports/presentation/pages/report_screen.dart';
import 'package:wealth_tracker/data/models/asset.dart';
import 'package:wealth_tracker/data/models/debt.dart';
import 'package:wealth_tracker/data/models/investment.dart';
import 'package:wealth_tracker/data/models/contribution.dart';
import 'package:wealth_tracker/features/dashboard/presentation/widgets/net_worth_chart.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Balance? _balance;
  IncomeSummary? _incomeSummary;
  ExpenseSummary? _expenseSummary;
  NetWorth? _netWorth;
  List<NetWorth> _historicalNetWorth = [];
  Map<String, double> _expenseInsights = {};

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    // Populate some initial data if boxes are empty for demonstration
    await _populateInitialData();

    final fetchedBalance = await balanceRepository.getLatestBalance();
    final fetchedIncomeSummary = await incomeSummaryRepository.getIncomeSummaryForMonth(DateTime.now());
    final fetchedExpenseSummary = await expenseSummaryRepository.getExpenseSummaryForMonth(DateTime.now());
    
    // Calculate and save net worth first, then fetch
    await netWorthService.calculateAndSaveNetWorth();
    final fetchedNetWorth = await netWorthService.getLatestNetWorth(); 
    final fetchedHistoricalNetWorth = await netWorthRepository.getAll();

    final fetchedExpenseInsights = await expenseSummaryRepository.getMonthlyExpenseInsights(DateTime.now());


    setState(() {
      _balance = fetchedBalance;
      _incomeSummary = fetchedIncomeSummary;
      _expenseSummary = fetchedExpenseSummary;
      _netWorth = fetchedNetWorth;
      _historicalNetWorth = fetchedHistoricalNetWorth;
      _expenseInsights = fetchedExpenseInsights;
      _isLoading = false;
    });
  }

  Future<void> _populateInitialData() async {
    // Check if data exists, if not, save some mock data
    if (await balanceRepository.getLatestBalance() == null) {
      await balanceRepository.saveBalance(Balance(amount: 5432.10, date: DateTime.now()));
    }
    if (await incomeSummaryRepository.getIncomeSummaryForMonth(DateTime.now()) == null) {
      await incomeSummaryRepository.saveIncomeSummary(IncomeSummary(
        totalIncome: 3500.00,
        primaryIncome: 3000.00,
        sideIncome: 500.00,
        date: DateTime.now(),
      ));
    }
    if (await expenseSummaryRepository.getExpenseSummaryForMonth(DateTime.now()) == null) {
      await expenseSummaryRepository.saveExpenseSummary(ExpenseSummary(
        totalExpenses: 2100.50,
        categoryExpenses: {
          'Rent': 1200.00,
          'Groceries': 300.50,
          'Transport': 150.00,
          'Utilities': 200.00,
          'Entertainment': 250.00,
        },
        date: DateTime.now(),
      ));
    }
    
    // Check if initial assets exist, if not, save some mock data
    if ((await assetRepository.getAllAssets()).isEmpty) {
      await assetRepository.addAsset(Asset(
        name: 'Main Home',
        type: 'Property',
        value: 250000.00,
        lastUpdated: DateTime.now(),
      ));
      await assetRepository.addAsset(Asset(
        name: 'Car',
        type: 'Vehicle',
        value: 20000.00,
        lastUpdated: DateTime.now(),
      ));
      await assetRepository.addAsset(Asset(
        name: 'Savings',
        type: 'Cash',
        value: 15000.00,
        lastUpdated: DateTime.now(),
      ));
    }

    // Check if initial investments exist, if not, save some mock data
    if ((await investmentRepository.getAllInvestments()).isEmpty) {
      await investmentRepository.addInvestment(Investment(
        name: 'Tech Stock Fund',
        type: 'Stock',
        contributedAmount: 10000.00,
        currentValue: 12000.00,
        lastUpdated: DateTime.now(),
        contributions: [Contribution(amount: 10000.00, date: DateTime(2022, 1, 1))],
      ));
    }

    // Check if initial debts exist, if not, save some mock data
    if ((await debtRepository.getAllDebts()).isEmpty) {
      await debtRepository.addDebt(Debt(
        name: 'Mortgage',
        amount: 150000.00,
        interestRate: 3.5,
        monthlyPayment: 700.00,
        dueDate: DateTime.now().add(const Duration(days: 10)),
        startDate: DateTime(2020, 1, 1),
        remainingBalance: 140000.00,
        type: 'Loan',
      ));
      await debtRepository.addDebt(Debt(
        name: 'Credit Card',
        amount: 5000.00,
        interestRate: 18.0,
        monthlyPayment: 100.00,
        dueDate: DateTime.now().add(const Duration(days: 5)),
        startDate: DateTime(2023, 5, 1),
        remainingBalance: 3000.00,
        type: 'Credit Card',
      ));
    }
  }


  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'en_US', symbol: '\$');

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dashboard')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long), // Icon for bills
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BillScreen()),
              );
              if (result == true) {
                _loadDashboardData();
              }
            },
          ),
          IconButton( // New IconButton for investments
            icon: const Icon(Icons.show_chart), // Icon for investments
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const InvestmentScreen()),
              );
              if (result == true) {
                _loadDashboardData();
              }
            },
          ),
          IconButton( // New IconButton for assets
            icon: const Icon(Icons.paid), // Icon for assets
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AssetScreen()),
              );
              if (result == true) {
                _loadDashboardData();
              }
            },
          ),
          IconButton( // New IconButton for notes
            icon: const Icon(Icons.note), // Icon for notes
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NoteScreen()),
              );
              if (result == true) {
                _loadDashboardData();
              }
            },
          ),
          IconButton( // New IconButton for reports
            icon: const Icon(Icons.bar_chart), // Icon for reports
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReportScreen()),
              );
            },
          ),
          IconButton( // New IconButton for recurring transactions
            icon: const Icon(Icons.autorenew), // Icon for recurring
            onPressed: () async {
              await recurringTransactionService.run();
              _loadDashboardData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Recurring transactions processed.')),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator( // Add RefreshIndicator for pull-to-refresh
        onRefresh: _loadDashboardData,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Display overspending alert if any
            if (_expenseInsights.isNotEmpty && _expenseInsights.values.any((insight) => insight > 0)) ...[
              Card(
                color: Colors.red.shade100,
                elevation: 2.0,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Overspending Alert!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
                      const SizedBox(height: 8.0),
                      ..._expenseInsights.entries
                          .where((entry) => entry.value > 0)
                          .map((entry) => Text(
                                'You are over budget by ${currencyFormat.format(entry.value)} in ${entry.key}.',
                                style: const TextStyle(color: Colors.red),
                              )),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
            ],
            if (_balance != null) ...[
              _buildBalanceCard(_balance!, currencyFormat),
              const SizedBox(height: 16.0),
            ],
            if (_incomeSummary != null) ...[
              _buildIncomeSummaryCard(_incomeSummary!, currencyFormat),
              const SizedBox(height: 16.0),
            ],
            if (_expenseSummary != null) ...[
              _buildExpenseSummaryCard(_expenseSummary!, currencyFormat),
              const SizedBox(height: 16.0),
            ],
            if (_netWorth != null) ...[
              _buildNetWorthCard(_netWorth!, currencyFormat),
              const SizedBox(height: 16.0),
            ],
            if (_balance == null && _incomeSummary == null && _expenseSummary == null && _netWorth == null)
              const Center(child: Text('No financial data available. Pull down to refresh or add new data.')),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const DebtScreen()),
          );
          if (result == true) {
            _loadDashboardData(); // Refresh dashboard
          }
        },
        child: const Icon(Icons.account_balance_wallet), // Changed icon
      ),
    );
  }

  Widget _buildBalanceCard(Balance balance, NumberFormat currencyFormat) {
    return Card(
      elevation: 4.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Current Balance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8.0),
            Text(
              currencyFormat.format(balance.amount),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            Text('As of: ${DateFormat.yMMMd().format(balance.date)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeSummaryCard(IncomeSummary incomeSummary, NumberFormat currencyFormat) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const IncomeScreen()),
        );
        if (result == true) {
          _loadDashboardData();
        }
      },
      child: Card(
        elevation: 4.0,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Monthly Income Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8.0),
              _buildInfoRow('Total Income:', currencyFormat.format(incomeSummary.totalIncome), Colors.green),
              _buildInfoRow('Primary Income:', currencyFormat.format(incomeSummary.primaryIncome)),
              _buildInfoRow('Side Income:', currencyFormat.format(incomeSummary.sideIncome)),
              Text('For: ${DateFormat.yMMMd().format(incomeSummary.date)}'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpenseSummaryCard(ExpenseSummary expenseSummary, NumberFormat currencyFormat) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ExpenseScreen()),
        );
        if (result == true) {
          _loadDashboardData();
        }
      },
      child: Card(
        elevation: 4.0,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Monthly Expense Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8.0),
              _buildInfoRow('Total Expenses:', currencyFormat.format(expenseSummary.totalExpenses), Colors.red),
              ...expenseSummary.categoryExpenses.entries.map((entry) => _buildInfoRow(
                    '${entry.key}:',
                    currencyFormat.format(entry.value),
                  )),
              Text('For: ${DateFormat.yMMMd().format(expenseSummary.date)}'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNetWorthCard(NetWorth netWorth, NumberFormat currencyFormat) {
    return Card(
      elevation: 4.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Net Worth', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8.0),
            _buildInfoRow('Total Assets:', currencyFormat.format(netWorth.totalAssets), Colors.blue),
            _buildInfoRow('Total Liabilities:', currencyFormat.format(netWorth.totalLiabilities), Colors.orange),
            _buildInfoRow('Net Worth:', currencyFormat.format(netWorth.netWorth), Colors.purple),
            Text('As of: ${DateFormat.yMMMd().format(netWorth.date)}'),
            const SizedBox(height: 16.0),
            NetWorthChart(historicalNetWorth: _historicalNetWorth),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: valueColor)),
        ],
      ),
    );
  }
}