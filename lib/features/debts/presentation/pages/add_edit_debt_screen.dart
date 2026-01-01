// lib/features/debts/presentation/pages/add_edit_debt_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/debt.dart';
import 'package:wealth_tracker/main.dart'; // To access debtRepository

class AddEditDebtScreen extends StatefulWidget {
  final Debt? debt; // Null for adding, provided for editing

  const AddEditDebtScreen({super.key, this.debt});

  @override
  State<AddEditDebtScreen> createState() => _AddEditDebtScreenState();
}

class _AddEditDebtScreenState extends State<AddEditDebtScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _amountController;
  late TextEditingController _interestRateController;
  late TextEditingController _monthlyPaymentController;
  late TextEditingController _remainingBalanceController;
  late DateTime _selectedDueDate;
  late DateTime _selectedStartDate;
  late String _selectedType;

  final List<String> _debtTypes = ['Loan', 'Credit Card'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.debt?.name ?? '');
    _amountController = TextEditingController(
      text: widget.debt?.amount.toStringAsFixed(2) ?? '',
    );
    _interestRateController = TextEditingController(
      text: widget.debt?.interestRate.toStringAsFixed(2) ?? '',
    );
    _monthlyPaymentController = TextEditingController(
      text: widget.debt?.monthlyPayment.toStringAsFixed(2) ?? '',
    );
    _remainingBalanceController = TextEditingController(
      text: widget.debt?.remainingBalance.toStringAsFixed(2) ?? '',
    );
    _selectedDueDate = widget.debt?.dueDate ?? DateTime.now();
    _selectedStartDate = widget.debt?.startDate ?? DateTime.now();
    _selectedType = widget.debt?.type ?? _debtTypes.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _interestRateController.dispose();
    _monthlyPaymentController.dispose();
    _remainingBalanceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(
    BuildContext context, {
    required bool isDueDate,
  }) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isDueDate ? _selectedDueDate : _selectedStartDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        if (isDueDate) {
          _selectedDueDate = picked;
        } else {
          _selectedStartDate = picked;
        }
      });
    }
  }

  void _saveDebt() async {
    if (_formKey.currentState!.validate()) {
      final newDebt = Debt(
        name: _nameController.text,
        amount: double.parse(_amountController.text),
        interestRate: double.parse(_interestRateController.text),
        monthlyPayment: double.parse(_monthlyPaymentController.text),
        dueDate: _selectedDueDate,
        startDate: _selectedStartDate,
        remainingBalance: double.parse(_remainingBalanceController.text),
        type: _selectedType,
      );

      if (widget.debt == null) {
        // Add new debt
        await debtRepository.addDebt(newDebt);
      } else {
        // Edit existing debt
        await debtRepository.updateDebt(widget.debt!.key, newDebt);
      }
      Navigator.pop(context, true); // Pop with true to indicate success
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.debt == null ? 'Add Debt' : 'Edit Debt'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Debt Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a debt name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Original Amount',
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
                controller: _interestRateController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Interest Rate (%)',
                  suffixText: '%',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an interest rate';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _monthlyPaymentController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monthly Payment',
                  prefixText: '\$',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a monthly payment';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _remainingBalanceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Remaining Balance',
                  prefixText: '\$',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter remaining balance';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              ListTile(
                title: const Text('Due Date'),
                trailing: Text(DateFormat.yMMMd().format(_selectedDueDate)),
                onTap: () => _selectDate(context, isDueDate: true),
              ),
              const SizedBox(height: 16.0),
              ListTile(
                title: const Text('Start Date'),
                trailing: Text(DateFormat.yMMMd().format(_selectedStartDate)),
                onTap: () => _selectDate(context, isDueDate: false),
              ),
              const SizedBox(height: 16.0),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Debt Type',
                  border: OutlineInputBorder(),
                ),
                items: _debtTypes
                    .map(
                      (type) =>
                          DropdownMenuItem(value: type, child: Text(type)),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                  });
                },
              ),
              const SizedBox(height: 32.0),
              ElevatedButton(
                onPressed: _saveDebt,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: Text(widget.debt == null ? 'Add Debt' : 'Update Debt'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
