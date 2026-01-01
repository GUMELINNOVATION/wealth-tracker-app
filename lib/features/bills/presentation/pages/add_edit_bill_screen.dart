// lib/features/bills/presentation/pages/add_edit_bill_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/bill.dart';
import 'package:wealth_tracker/main.dart'; // To access billRepository

class AddEditBillScreen extends StatefulWidget {
  final Bill? bill; // Null for adding, provided for editing

  const AddEditBillScreen({super.key, this.bill});

  @override
  State<AddEditBillScreen> createState() => _AddEditBillScreenState();
}

class _AddEditBillScreenState extends State<AddEditBillScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _amountController;
  late DateTime _selectedDueDate;
  late bool _isRecurring;
  late String? _selectedFrequency;
  late bool _isPaid;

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
    _nameController = TextEditingController(text: widget.bill?.name ?? '');
    _amountController = TextEditingController(
      text: widget.bill?.amount.toStringAsFixed(2) ?? '',
    );
    _selectedDueDate = widget.bill?.dueDate ?? DateTime.now();
    _isRecurring = widget.bill?.isRecurring ?? false;
    _selectedFrequency = widget.bill?.frequency;
    _isPaid = widget.bill?.isPaid ?? false;

    if (_isRecurring && _selectedFrequency == null) {
      _selectedFrequency = _frequencies.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDueDate) {
      setState(() {
        _selectedDueDate = picked;
      });
    }
  }

  void _saveBill() async {
    if (_formKey.currentState!.validate()) {
      final newBill = Bill(
        name: _nameController.text,
        amount: double.parse(_amountController.text),
        dueDate: _selectedDueDate,
        isPaid: _isPaid,
        isRecurring: _isRecurring,
        frequency: _isRecurring ? _selectedFrequency : null,
      );

      if (widget.bill == null) {
        // Add new bill
        await billRepository.addBill(newBill);
      } else {
        // Edit existing bill
        await billRepository.updateBill(widget.bill!.key, newBill);
      }
      Navigator.pop(context, true); // Pop with true to indicate success
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.bill == null ? 'Add Bill' : 'Edit Bill'),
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
                  labelText: 'Bill Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a bill name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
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
              ListTile(
                title: const Text('Due Date'),
                trailing: Text(DateFormat.yMMMd().format(_selectedDueDate)),
                onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 16.0),
              Row(
                children: [
                  Checkbox(
                    value: _isRecurring,
                    onChanged: (value) {
                      setState(() {
                        _isRecurring = value!;
                        if (!_isRecurring) {
                          _selectedFrequency = null;
                        } else {
                          _selectedFrequency ??= _frequencies.first;
                        }
                      });
                    },
                  ),
                  const Text('Is Recurring Bill?'),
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
              const SizedBox(height: 16.0),
              Row(
                children: [
                  Checkbox(
                    value: _isPaid,
                    onChanged: (value) {
                      setState(() {
                        _isPaid = value!;
                      });
                    },
                  ),
                  const Text('Is Paid?'),
                ],
              ),
              const SizedBox(height: 32.0),
              ElevatedButton(
                onPressed: _saveBill,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: Text(widget.bill == null ? 'Add Bill' : 'Update Bill'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
