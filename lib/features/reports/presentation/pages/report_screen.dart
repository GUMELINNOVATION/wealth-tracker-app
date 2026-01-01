import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/main.dart'; // To access reportService
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:excel/excel.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTime _selectedMonth = DateTime.now();
  Map<String, dynamic>? _monthlyReport;
  bool _isLoading = false;

  Future<void> _selectMonth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null && picked.month != _selectedMonth.month) {
      setState(() {
        _selectedMonth = picked;
        _monthlyReport = null; // Reset report when month changes
      });
    }
  }

  Future<void> _generateMonthlyReport() async {
    setState(() {
      _isLoading = true;
    });
    final report = await reportService.generateMonthlyReport(_selectedMonth);
    setState(() {
      _monthlyReport = report;
      _isLoading = false;
    });
  }

  Future<void> _exportToPdf() async {
    if (_monthlyReport == null) return;

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Monthly Report for ${DateFormat.yMMM().format(_monthlyReport!['month'])}',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 16.0),
              if (_monthlyReport!['incomeSummary'] != null) ...[
                pw.Text(
                  'Income Summary:',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Total Income: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(_monthlyReport!['incomeSummary'].totalIncome)}',
                ),
              ],
              if (_monthlyReport!['expenseSummary'] != null) ...[
                pw.SizedBox(height: 16.0),
                pw.Text(
                  'Expense Summary:',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Total Expenses: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(_monthlyReport!['expenseSummary'].totalExpenses)}',
                ),
              ],
              if (_monthlyReport!['netWorth'] != null) ...[
                pw.SizedBox(height: 16.0),
                pw.Text(
                  'Net Worth at end of month:',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Net Worth: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(_monthlyReport!['netWorth'].netWorth)}',
                ),
              ],
            ],
          );
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/monthly_report.pdf");
    await file.writeAsBytes(await pdf.save());
    OpenFile.open(file.path);
  }

  Future<void> _exportToExcel() async {
    if (_monthlyReport == null) return;

    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Monthly Report'];

    sheetObject.cell(CellIndex.indexByString("A1")).value = TextCellValue(
      'Monthly Report for ${DateFormat.yMMM().format(_monthlyReport!['month'])}',
    );

    if (_monthlyReport!['incomeSummary'] != null) {
      sheetObject.cell(CellIndex.indexByString("A3")).value = TextCellValue(
        'Income Summary',
      );
      sheetObject.cell(CellIndex.indexByString("A4")).value = TextCellValue(
        'Total Income',
      );
      sheetObject.cell(CellIndex.indexByString("B4")).value = DoubleCellValue(
        _monthlyReport!['incomeSummary'].totalIncome,
      );
    }

    if (_monthlyReport!['expenseSummary'] != null) {
      sheetObject.cell(CellIndex.indexByString("A6")).value = TextCellValue(
        'Expense Summary',
      );
      sheetObject.cell(CellIndex.indexByString("A7")).value = TextCellValue(
        'Total Expenses',
      );
      sheetObject.cell(CellIndex.indexByString("B7")).value = DoubleCellValue(
        _monthlyReport!['expenseSummary'].totalExpenses,
      );
    }

    if (_monthlyReport!['netWorth'] != null) {
      sheetObject.cell(CellIndex.indexByString("A9")).value = TextCellValue(
        'Net Worth',
      );
      sheetObject.cell(CellIndex.indexByString("A10")).value = TextCellValue(
        'Net Worth',
      );
      sheetObject.cell(CellIndex.indexByString("B10")).value = DoubleCellValue(
        _monthlyReport!['netWorth'].netWorth,
      );
    }

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/monthly_report.xlsx");
    await file.writeAsBytes(excel.encode()!);
    OpenFile.open(file.path);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => _selectMonth(context),
                  child: Text(
                    'Select Month: ${DateFormat.yMMM().format(_selectedMonth)}',
                  ),
                ),
                const SizedBox(width: 16.0),
                ElevatedButton(
                  onPressed: _generateMonthlyReport,
                  child: const Text('Generate Report'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_monthlyReport != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _exportToPdf,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Export PDF'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _exportToExcel,
                    icon: const Icon(Icons.table_chart),
                    label: const Text('Export Excel'),
                  ),
                ],
              ),
            const SizedBox(height: 20),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _monthlyReport == null
                ? const Center(
                    child: Text('Select a month and generate a report.'),
                  )
                : Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Monthly Report for ${DateFormat.yMMM().format(_monthlyReport!['month'])}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16.0),
                          if (_monthlyReport!['incomeSummary'] != null) ...[
                            const Text(
                              'Income Summary:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Total Income: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(_monthlyReport!['incomeSummary'].totalIncome)}',
                            ),
                          ],
                          if (_monthlyReport!['expenseSummary'] != null) ...[
                            const SizedBox(height: 16.0),
                            const Text(
                              'Expense Summary:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Total Expenses: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(_monthlyReport!['expenseSummary'].totalExpenses)}',
                            ),
                          ],
                          if (_monthlyReport!['netWorth'] != null) ...[
                            const SizedBox(height: 16.0),
                            const Text(
                              'Net Worth at end of month:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Net Worth: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(_monthlyReport!['netWorth'].netWorth)}',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
