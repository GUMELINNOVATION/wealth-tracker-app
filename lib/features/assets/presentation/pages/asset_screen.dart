import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wealth_tracker/data/models/asset.dart';
import 'package:wealth_tracker/main.dart'; // To access assetRepository
import 'package:wealth_tracker/features/assets/presentation/pages/add_edit_asset_screen.dart';

class AssetScreen extends StatefulWidget {
  const AssetScreen({super.key});

  @override
  State<AssetScreen> createState() => _AssetScreenState();
}

class _AssetScreenState extends State<AssetScreen> {
  List<Asset> _assetList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAssets();
  }

  Future<void> _loadAssets() async {
    setState(() {
      _isLoading = true;
    });
    final assets = await assetRepository.getAllAssets();
    setState(() {
      _assetList = assets;
      _isLoading = false;
    });
  }

  Future<void> _navigateToAddEditAsset({Asset? asset}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditAssetScreen(asset: asset)),
    );
    if (result == true) {
      _loadAssets(); // Refresh the list if an asset was added or edited
    }
  }

  Future<void> _deleteAsset(Asset asset) async {
    final bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Asset'),
        content: const Text('Are you sure you want to delete this asset entry?'),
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
      await assetRepository.deleteAsset(asset.key);
      _loadAssets(); // Refresh the list after deletion
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assets'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _assetList.isEmpty
              ? const Center(child: Text('No assets yet. Add some!'))
              : ListView.builder(
                  itemCount: _assetList.length,
                  itemBuilder: (context, index) {
                    final asset = _assetList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: ListTile(
                        title: Text(asset.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Type: ${asset.type}'),
                            Text('Value: ${NumberFormat.currency(locale: 'en_US', symbol: '\$').format(asset.value)}'),
                            Text('Last Updated: ${DateFormat.yMMMd().format(asset.lastUpdated)}'),
                          ],
                        ),
                        onTap: () => _navigateToAddEditAsset(asset: asset),
                        onLongPress: () => _deleteAsset(asset),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEditAsset(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
