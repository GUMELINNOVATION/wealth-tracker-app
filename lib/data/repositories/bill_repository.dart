// lib/data/repositories/bill_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/bill.dart';

class BillRepository {
  final HiveService _hiveService;
  static const String _billBox = 'billBox';

  BillRepository(this._hiveService);

  Future<void> addBill(Bill bill) async {
    await _hiveService.add<Bill>(_billBox, bill);
  }

  Future<List<Bill>> getAllBills() async {
    return await _hiveService.getAll<Bill>(_billBox);
  }

  Future<void> updateBill(dynamic key, Bill bill) async {
    final box = await _hiveService.openBox<Bill>(_billBox);
    await box.put(key, bill);
  }

  Future<void> deleteBill(dynamic key) async {
    final box = await _hiveService.openBox<Bill>(_billBox);
    await box.delete(key);
  }
}
