// lib/features/expenses/presentation/pages/add_edit_expense_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/expense.dart';
import 'package:wealth_tracker/data/models/category.dart';
import 'package:wealth_tracker/main.dart'; // To access expenseRepository and categoryRepository

class AddEditExpenseScreen extends StatefulWidget {
  final Expense? expense; // Null for adding, provided for editing

  const AddEditExpenseScreen({super.key, this.expense});

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late DateTime _selectedDate;
  late String _selectedCategory;
  List<Category> _categories = [];
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.expense?.amount.toStringAsFixed(2) ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.expense?.description ?? '',
    );
    _selectedDate = widget.expense?.date ?? DateTime.now();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final fetchedCategories = await categoryRepository.getAllCategories();
    setState(() {
      _categories = fetchedCategories;
      // Set selected category to existing expense's category or a default one
      _selectedCategory = widget.expense?.category ?? _categories.first.name;
      _isLoadingCategories = false;
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveExpense() async {
    if (_formKey.currentState!.validate()) {
      final newExpense = Expense(
        amount: double.parse(_amountController.text),
        description: _descriptionController.text,
        date: _selectedDate,
        category: _selectedCategory,
      );

      if (widget.expense == null) {
        // Add new expense
        await expenseRepository.addExpense(newExpense);
        await expenseSummaryRepository.calculateAndSaveMonthlySummary(
          newExpense.date,
        ); // Recalculate summary
      } else {
        // Edit existing expense
        await expenseRepository.updateExpense(widget.expense!.key, newExpense);
        // Also recalculate for the original expense's month if date changed
        if (newExpense.date.month != widget.expense!.date.month ||
            newExpense.date.year != widget.expense!.date.year) {
          await expenseSummaryRepository.calculateAndSaveMonthlySummary(
            widget.expense!.date,
          );
        }
        await expenseSummaryRepository.calculateAndSaveMonthlySummary(
          newExpense.date,
        ); // Recalculate summary
      }
      Navigator.pop(context, true); // Pop with true to indicate success
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null ? 'Add Expense' : 'Edit Expense'),
      ),
      body: _isLoadingCategories
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixText: '\$',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter an amount';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16.0),
                    ListTile(
                      title: const Text('Date'),
                      trailing: Text(DateFormat.yMMMd().format(_selectedDate)),
                      onTap: () => _selectDate(context),
                    ),
                    const SizedBox(height: 16.0),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: _categories
                          .map(
                            (category) => DropdownMenuItem(
                              value: category.name,
                              child: Text(category.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value!;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a category';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32.0),
                    ElevatedButton(
                      onPressed: _saveExpense,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        textStyle: const TextStyle(fontSize: 18),
                      ),
                      child: Text(
                        widget.expense == null
                            ? 'Add Expense'
                            : 'Update Expense',
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
