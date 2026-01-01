// lib/features/assets/presentation/pages/add_edit_asset_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/asset.dart';
import 'package:wealth_tracker/main.dart'; // To access assetRepository

class AddEditAssetScreen extends StatefulWidget {
  final Asset? asset; // Null for adding, provided for editing

  const AddEditAssetScreen({super.key, this.asset});

  @override
  State<AddEditAssetScreen> createState() => _AddEditAssetScreenState();
}

class _AddEditAssetScreenState extends State<AddEditAssetScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _valueController;
  late DateTime _lastUpdated;
  late String _selectedType;

  final List<String> _assetTypes = [
    'Cash',
    'Property',
    'Vehicle',
    'Business',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.asset?.name ?? '');
    _valueController = TextEditingController(
      text: widget.asset?.value.toStringAsFixed(2) ?? '',
    );
    _lastUpdated = widget.asset?.lastUpdated ?? DateTime.now();
    _selectedType = widget.asset?.type ?? _assetTypes.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _valueController.dispose();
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

  void _saveAsset() async {
    if (_formKey.currentState!.validate()) {
      final newAsset = Asset(
        name: _nameController.text,
        type: _selectedType,
        value: double.parse(_valueController.text),
        lastUpdated: _lastUpdated,
      );

      if (widget.asset == null) {
        // Add new asset
        await assetRepository.addAsset(newAsset);
      } else {
        // Edit existing asset
        await assetRepository.updateAsset(widget.asset!.key, newAsset);
      }
      Navigator.pop(context, true); // Pop with true to indicate success
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.asset == null ? 'Add Asset' : 'Edit Asset'),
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
                  labelText: 'Asset Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an asset name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _valueController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Value',
                  prefixText: '\$',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter value';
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
                  labelText: 'Asset Type',
                  border: OutlineInputBorder(),
                ),
                items: _assetTypes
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
                onPressed: _saveAsset,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: Text(
                  widget.asset == null ? 'Add Asset' : 'Update Asset',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
