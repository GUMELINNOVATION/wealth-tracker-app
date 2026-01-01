// lib/features/savings/presentation/pages/add_edit_investment_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/investment.dart';
import 'package:wealth_tracker/main.dart'; // To access investmentRepository

class AddEditInvestmentScreen extends StatefulWidget {
  final Investment? investment; // Null for adding, provided for editing

  const AddEditInvestmentScreen({super.key, this.investment});

  @override
  State<AddEditInvestmentScreen> createState() =>
      _AddEditInvestmentScreenState();
}

class _AddEditInvestmentScreenState extends State<AddEditInvestmentScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _contributedAmountController;
  late TextEditingController _currentValueController;
  late DateTime _lastUpdated;
  late String _selectedType;
  List<Contribution> _contributions = [];

  final List<String> _investmentTypes = [
    'Savings',
    'Emergency Fund',
    '401K',
    'Stock',
    'Crypto',
    'Real Estate',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.investment?.name ?? '',
    );
    _contributedAmountController = TextEditingController(
      text: widget.investment?.contributedAmount.toStringAsFixed(2) ?? '',
    );
    _currentValueController = TextEditingController(
      text: widget.investment?.currentValue.toStringAsFixed(2) ?? '',
    );
    _lastUpdated = widget.investment?.lastUpdated ?? DateTime.now();
    _selectedType = widget.investment?.type ?? _investmentTypes.first;
    _contributions = widget.investment?.contributions ?? [];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contributedAmountController.dispose();
    _currentValueController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _lastUpdated,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _lastUpdated) {
      setState(() {
        _lastUpdated = picked;
      });
    }
  }

  void _saveInvestment() async {
    if (_formKey.currentState!.validate()) {
      final newInvestment = Investment(
        name: _nameController.text,
        type: _selectedType,
        contributedAmount: double.parse(_contributedAmountController.text),
        currentValue: double.parse(_currentValueController.text),
        lastUpdated: _lastUpdated,
        contributions:
            _contributions, // Will handle adding new contributions separately
      );

      if (widget.investment == null) {
        // Add new investment
        await investmentRepository.addInvestment(newInvestment);
      } else {
        // Edit existing investment
        await investmentRepository.updateInvestment(
          widget.investment!.key,
          newInvestment,
        );
      }
      Navigator.pop(context, true); // Pop with true to indicate success
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.investment == null ? 'Add Investment' : 'Edit Investment',
        ),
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
                  labelText: 'Investment Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an investment name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _contributedAmountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Contributed Amount',
                  prefixText: '\$',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter contributed amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _currentValueController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Current Value',
                  prefixText: '\$',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter current value';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              ListTile(
                title: const Text('Last Updated Date'),
                trailing: Text(DateFormat.yMMMd().format(_lastUpdated)),
                onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 16.0),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Investment Type',
                  border: OutlineInputBorder(),
                ),
                items: _investmentTypes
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
                onPressed: _saveInvestment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: Text(
                  widget.investment == null
                      ? 'Add Investment'
                      : 'Update Investment',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
