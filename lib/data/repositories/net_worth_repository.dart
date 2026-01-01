// lib/data/repositories/net_worth_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/net_worth.dart';

class NetWorthRepository {
  final HiveService _hiveService;
  static const String _netWorthBox = 'netWorthBox';

  NetWorthRepository(this._hiveService);

  Future<void> saveNetWorth(NetWorth netWorth) async {
    await _hiveService.add<NetWorth>(_netWorthBox, netWorth);
  }

  Future<NetWorth?> getLatestNetWorth() async {
    final netWorths = await _hiveService.getAll<NetWorth>(_netWorthBox);
    if (netWorths.isEmpty) return null;
    netWorths.sort((a, b) => b.date.compareTo(a.date)); // Sort by date descending
    return netWorths.first;
  }
}
