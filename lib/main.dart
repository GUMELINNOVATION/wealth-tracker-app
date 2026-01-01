import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:wealth_tracker/features/dashboard/presentation/pages/dashboard_screen.dart';
import 'package:wealth_tracker/features/auth/presentation/pages/auth_wrapper.dart';
import 'package:wealth_tracker/data/models/balance.g.dart';
import 'package:wealth_tracker/data/models/income_summary.g.dart';
import 'package:wealth_tracker/data/models/expense_summary.g.dart';
import 'package:wealth_tracker/data/models/net_worth.g.dart';
import 'package:wealth_tracker/data/models/income.g.dart';
import 'package:wealth_tracker/data/models/expense.g.dart';
import 'package:wealth_tracker/data/models/category.g.dart';
import 'package:wealth_tracker/data/models/budget.g.dart';
import 'package:wealth_tracker/data/models/debt.g.dart';
import 'package:wealth_tracker/data/models/bill.g.dart';
import 'package:wealth_tracker/data/models/investment.g.dart';
import 'package:wealth_tracker/data/models/asset.g.dart';
import 'package:wealth_tracker/data/models/note.g.dart';
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/repositories/balance_repository.dart';
import 'package:wealth_tracker/data/repositories/income_summary_repository.dart';
import 'package:wealth_tracker/data/repositories/expense_summary_repository.dart';
import 'package:wealth_tracker/data/repositories/net_worth_repository.dart';
import 'package:wealth_tracker/data/repositories/income_repository.dart';
import 'package:wealth_tracker/data/repositories/category_repository.dart';
import 'package:wealth_tracker/data/repositories/expense_repository.dart';
import 'package:wealth_tracker/data/repositories/budget_repository.dart';
import 'package:wealth_tracker/data/repositories/debt_repository.dart';
import 'package:wealth_tracker/data/repositories/bill_repository.dart';
import 'package:wealth_tracker/data/repositories/investment_repository.dart';
import 'package:wealth_tracker/data/repositories/asset_repository.dart';
import 'package:wealth_tracker/data/repositories/note_repository.dart';
import 'package:wealth_tracker/core/services/net_worth_service.dart';
import 'package:wealth_tracker/core/services/report_service.dart';
import 'package:wealth_tracker/core/services/recurring_transaction_service.dart';
import 'package:wealth_tracker/core/services/auth_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:wealth_tracker/firebase_options.dart';

// Global instances
final hiveService = HiveService();
late final BalanceRepository balanceRepository;
late final IncomeSummaryRepository incomeSummaryRepository;
late final ExpenseSummaryRepository expenseSummaryRepository;
late final NetWorthRepository netWorthRepository;
late final IncomeRepository incomeRepository;
late final CategoryRepository categoryRepository;
late final ExpenseRepository expenseRepository;
late final BudgetRepository budgetRepository;
late final DebtRepository debtRepository;
late final BillRepository billRepository;
late final InvestmentRepository investmentRepository;
late final AssetRepository assetRepository;
late final NetWorthService netWorthService;
late final NoteRepository noteRepository;
late final ReportService reportService;
late final RecurringTransactionService recurringTransactionService;
late final AuthService authService;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await Hive.initFlutter();
  Hive.registerAdapter(BalanceAdapter());
  Hive.registerAdapter(IncomeSummaryAdapter());
  Hive.registerAdapter(ExpenseSummaryAdapter());
  Hive.registerAdapter(NetWorthAdapter());
  Hive.registerAdapter(IncomeAdapter());
  Hive.registerAdapter(ExpenseAdapter());
  Hive.registerAdapter(CategoryAdapter());
  Hive.registerAdapter(BudgetAdapter());
  Hive.registerAdapter(DebtAdapter());
  Hive.registerAdapter(BillAdapter());
  Hive.registerAdapter(InvestmentAdapter());
  Hive.registerAdapter(ContributionAdapter());
  Hive.registerAdapter(AssetAdapter());
  Hive.registerAdapter(NoteAdapter());

  // Initialize repositories
  balanceRepository = BalanceRepository(hiveService);
  incomeSummaryRepository = IncomeSummaryRepository(hiveService, incomeRepository);
  expenseSummaryRepository = ExpenseSummaryRepository(hiveService, expenseRepository, budgetRepository);
  netWorthRepository = NetWorthRepository(hiveService);
  incomeRepository = IncomeRepository(hiveService);
  categoryRepository = CategoryRepository(hiveService);
  expenseRepository = ExpenseRepository(hiveService);
  budgetRepository = BudgetRepository(hiveService);
  debtRepository = DebtRepository(hiveService);
  billRepository = BillRepository(hiveService);
  investmentRepository = InvestmentRepository(hiveService);
  assetRepository = AssetRepository(hiveService);
  netWorthService = NetWorthService(assetRepository, investmentRepository, debtRepository, netWorthRepository);
  noteRepository = NoteRepository(hiveService);
  reportService = ReportService(incomeSummaryRepository, expenseSummaryRepository, netWorthRepository);
  recurringTransactionService = RecurringTransactionService(billRepository, incomeRepository);
  authService = AuthService();

  // Initialize default categories
  await categoryRepository.initializeDefaultCategories();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const AuthWrapper(),
    );
  }
}
