// lib/features/income/presentation/pages/add_edit_income_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/income.dart';
import 'package:wealth_tracker/main.dart'; // To access incomeRepository

class AddEditIncomeScreen extends StatefulWidget {
  final Income? income; // Null for adding, provided for editing

  const AddEditIncomeScreen({super.key, this.income});

  @override
  State<AddEditIncomeScreen> createState() => _AddEditIncomeScreenState();
}

class _AddEditIncomeScreenState extends State<AddEditIncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late DateTime _selectedDate;
  late String _selectedType;
  late bool _isRecurring;
  late String? _selectedFrequency;

  final List<String> _incomeTypes = [
    'Primary',
    'Side',
    'Recurring',
    'One-time',
  ];
  final List<String> _frequencies = [
    'Daily',
    'Weekly',
    'Bi-Weekly',
    'Monthly',
    'Quarterly',
    'Annually',
  ];

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.income?.amount.toStringAsFixed(2) ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.income?.description ?? '',
    );
    _selectedDate = widget.income?.date ?? DateTime.now();
    _selectedType = widget.income?.type ?? _incomeTypes.first;
    _isRecurring = widget.income?.isRecurring ?? false;
    _selectedFrequency = widget.income?.frequency;

    if (_isRecurring && _selectedFrequency == null) {
      _selectedFrequency = _frequencies.first;
    }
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

  void _saveIncome() async {
    if (_formKey.currentState!.validate()) {
      final newIncome = Income(
        amount: double.parse(_amountController.text),
        description: _descriptionController.text,
        date: _selectedDate,
        type: _selectedType,
        isRecurring: _isRecurring,
        frequency: _isRecurring ? _selectedFrequency : null,
      );

      if (widget.income == null) {
        // Add new income
        await incomeRepository.addIncome(newIncome);
        await incomeSummaryRepository.calculateAndSaveMonthlySummary(
          newIncome.date,
        ); // Recalculate summary
      } else {
        // Edit existing income
        await incomeRepository.updateIncome(widget.income!.key, newIncome);
        // Also recalculate for the original income's month if date changed
        if (newIncome.date.month != widget.income!.date.month ||
            newIncome.date.year != widget.income!.date.year) {
          await incomeSummaryRepository.calculateAndSaveMonthlySummary(
            widget.income!.date,
          );
        }
        await incomeSummaryRepository.calculateAndSaveMonthlySummary(
          newIncome.date,
        ); // Recalculate summary
      }
      Navigator.pop(context, true); // Pop with true to indicate success
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.income == null ? 'Add Income' : 'Edit Income'),
      ),
      body: Padding(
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
                initialValue: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Income Type',
                  border: OutlineInputBorder(),
                ),
                items: _incomeTypes
                    .map(
                      (type) =>
                          DropdownMenuItem(value: type, child: Text(type)),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                    if (_selectedType == 'Recurring') {
                      _isRecurring = true;
                      _selectedFrequency ??= _frequencies.first;
                    } else {
                      _isRecurring = false;
                      _selectedFrequency = null;
                    }
                  });
                },
              ),
              const SizedBox(height: 16.0),
              Row(
                children: [
                  Checkbox(
                    value: _isRecurring,
                    onChanged: (value) {
                      setState(() {
                        _isRecurring = value!;
                        if (_isRecurring) {
                          _selectedType = 'Recurring';
                          _selectedFrequency ??= _frequencies.first;
                        } else {
                          // If unchecked, revert type if it was Recurring
                          if (_selectedType == 'Recurring') {
                            _selectedType = _incomeTypes.firstWhere(
                              (type) => type != 'Recurring',
                            );
                          }
                          _selectedFrequency = null;
                        }
                      });
                    },
                  ),
                  const Text('Is Recurring Income?'),
                ],
              ),
              if (_isRecurring) ...[
                const SizedBox(height: 16.0),
                DropdownButtonFormField<String>(
                  initialValue: _selectedFrequency,
                  decoration: const InputDecoration(
                    labelText: 'Frequency',
                    border: OutlineInputBorder(),
                  ),
                  items: _frequencies
                      .map(
                        (freq) =>
                            DropdownMenuItem(value: freq, child: Text(freq)),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedFrequency = value!;
                    });
                  },
                  validator: (value) {
                    if (_isRecurring && (value == null || value.isEmpty)) {
                      return 'Please select a frequency';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 32.0),
              ElevatedButton(
                onPressed: _saveIncome,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: Text(
                  widget.income == null ? 'Add Income' : 'Update Income',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
