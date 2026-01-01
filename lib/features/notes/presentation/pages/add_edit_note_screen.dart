// lib/features/notes/presentation/pages/add_edit_note_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/note.dart';
import 'package:wealth_tracker/main.dart'; // To access noteRepository

class AddEditNoteScreen extends StatefulWidget {
  final Note? note; // Null for adding, provided for editing

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late DateTime _selectedDate;
  late String _selectedType;
  late bool _isCompleted;

  final List<String> _noteTypes = ['Note', 'Reminder', 'Goal'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(
      text: widget.note?.content ?? '',
    );
    _selectedDate = widget.note?.date ?? DateTime.now();
    _selectedType = widget.note?.type ?? _noteTypes.first;
    _isCompleted = widget.note?.isCompleted ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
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

  void _saveNote() async {
    if (_formKey.currentState!.validate()) {
      final newNote = Note(
        title: _titleController.text,
        content: _contentController.text,
        date: _selectedDate,
        type: _selectedType,
        isCompleted: _isCompleted,
      );

      if (widget.note == null) {
        // Add new note
        await noteRepository.addNote(newNote);
      } else {
        // Edit existing note
        await noteRepository.updateNote(widget.note!.key, newNote);
      }
      Navigator.pop(context, true); // Pop with true to indicate success
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'Add Note' : 'Edit Note'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(
                  labelText: 'Content',
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter content';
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
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                ),
                items: _noteTypes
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
              const SizedBox(height: 16.0),
              Row(
                children: [
                  Checkbox(
                    value: _isCompleted,
                    onChanged: (value) {
                      setState(() {
                        _isCompleted = value!;
                      });
                    },
                  ),
                  const Text('Is Completed?'),
                ],
              ),
              const SizedBox(height: 32.0),
              ElevatedButton(
                onPressed: _saveNote,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: Text(widget.note == null ? 'Add Note' : 'Update Note'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
