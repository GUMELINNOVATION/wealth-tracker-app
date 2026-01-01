import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/note.dart';
import 'package:wealth_tracker/main.dart'; // To access noteRepository
import 'package:wealth_tracker/features/notes/presentation/pages/add_edit_note_screen.dart';

class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key});

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  List<Note> _noteList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    setState(() {
      _isLoading = true;
    });
    final notes = await noteRepository.getAllNotes();
    setState(() {
      _noteList = notes;
      _isLoading = false;
    });
  }

  Future<void> _navigateToAddEditNote({Note? note}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditNoteScreen(note: note)),
    );
    if (result == true) {
      _loadNotes(); // Refresh the list if a note was added or edited
    }
  }

  Future<void> _deleteNote(Note note) async {
    final bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ?? false;

    if (confirmDelete) {
      await noteRepository.deleteNote(note.key);
      _loadNotes(); // Refresh the list after deletion
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes & Goals'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _noteList.isEmpty
              ? const Center(child: Text('No notes yet. Add some!'))
              : ListView.builder(
                  itemCount: _noteList.length,
                  itemBuilder: (context, index) {
                    final note = _noteList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: ListTile(
                        title: Text(note.title),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(note.content),
                            Text('Type: ${note.type} - ${DateFormat.yMMMd().format(note.date)}'),
                          ],
                        ),
                        trailing: Checkbox(
                          value: note.isCompleted,
                          onChanged: (bool? value) async {
                            if (value != null) {
                              note.isCompleted = value;
                              await noteRepository.updateNote(note.key, note);
                              _loadNotes(); // Refresh UI
                            }
                          },
                        ),
                        onTap: () => _navigateToAddEditNote(note: note),
                        onLongPress: () => _deleteNote(note),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEditNote(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
