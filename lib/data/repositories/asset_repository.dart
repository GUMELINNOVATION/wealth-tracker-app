// lib/data/repositories/asset_repository.dart
import 'package:wealth_tracker/core/services/hive_service.dart';
import 'package:wealth_tracker/data/models/asset.dart';

class AssetRepository {
  final HiveService _hiveService;
  static const String _assetBox = 'assetBox';

  AssetRepository(this._hiveService);

  Future<void> addAsset(Asset asset) async {
    await _hiveService.add<Asset>(_assetBox, asset);
  }

  Future<List<Asset>> getAllAssets() async {
    return await _hiveService.getAll<Asset>(_assetBox);
  }

  Future<void> updateAsset(dynamic key, Asset asset) async {
    final box = await _hiveService.openBox<Asset>(_assetBox);
    await box.put(key, asset);
  }

  Future<void> deleteAsset(dynamic key) async {
    final box = await _hiveService.openBox<Asset>(_assetBox);
    await box.delete(key);
  }
}
