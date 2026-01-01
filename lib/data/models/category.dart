// lib/data/models/category.dart
import 'package:hive/hive.dart';

part 'category.g.dart';

@HiveType(typeId: 6) // Unique typeId
class Category extends HiveObject {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final bool isDefault; // To distinguish predefined categories from user-defined ones

  Category({
    required this.name,
    this.isDefault = false,
  });
}
