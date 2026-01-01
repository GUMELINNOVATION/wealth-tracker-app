// lib/data/models/asset.dart
import 'package:hive/hive.dart';

part 'asset.g.dart';

@HiveType(typeId: 12) // Unique typeId
class Asset extends HiveObject {
  @HiveField(0)
  final String name;
  @HiveField(1)
  final String type; // 'Cash', 'Property', 'Vehicle', 'Business', 'Other'
  @HiveField(2)
  double value;
  @HiveField(3)
  DateTime lastUpdated;

  Asset({
    required this.name,
    required this.type,
    required this.value,
    required this.lastUpdated,
  });

  // Method to update asset value
  void updateValue(double newValue) {
    if (newValue >= 0) {
      value = newValue;
      lastUpdated = DateTime.now();
    }
  }
}
