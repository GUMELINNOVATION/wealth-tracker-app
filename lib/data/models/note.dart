// lib/data/models/note.dart
import 'package:hive/hive.dart';

part 'note.g.dart';

@HiveType(typeId: 13) // Unique typeId
class Note extends HiveObject {
  @HiveField(0)
  final String title;
  @HiveField(1)
  final String content;
  @HiveField(2)
  final DateTime date;
  @HiveField(3)
  final String type; // 'Note', 'Reminder', 'Goal'
  @HiveField(4)
  bool isCompleted;
  @HiveField(5)
  final String? linkedItemId; // e.g., key of a Bill, Debt, etc.
  @HiveField(6)
  final String? linkedItemType; // e.g., 'Bill', 'Debt', etc.

  Note({
    required this.title,
    required this.content,
    required this.date,
    required this.type,
    this.isCompleted = false,
    this.linkedItemId,
    this.linkedItemType,
  });
}
