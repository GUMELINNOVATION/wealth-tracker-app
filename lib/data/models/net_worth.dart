// lib/data/models/net_worth.dart
import 'package:hive/hive.dart';

part 'net_worth.g.dart';

@HiveType(typeId: 3)
class NetWorth extends HiveObject {
  @HiveField(0)
  final double totalAssets;

  @HiveField(1)
  final double totalLiabilities;

  @HiveField(2)
  final double netWorth; // Calculated: totalAssets - totalLiabilities

  @HiveField(3)
  final DateTime date;

  NetWorth({
    required this.totalAssets,
    required this.totalLiabilities,
    required this.netWorth,
    required this.date,
  });
}
