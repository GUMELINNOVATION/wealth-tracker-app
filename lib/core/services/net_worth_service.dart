// lib/core/services/net_worth_service.dart
import 'package:wealth_tracker/data/models/net_worth.dart';
import 'package:wealth_tracker/data/repositories/asset_repository.dart';
import 'package:wealth_tracker/data/repositories/investment_repository.dart';
import 'package:wealth_tracker/data/repositories/debt_repository.dart';
import 'package:wealth_tracker/data/repositories/net_worth_repository.dart';

class NetWorthService {
  final AssetRepository _assetRepository;
  final InvestmentRepository _investmentRepository;
  final DebtRepository _debtRepository;
  final NetWorthRepository _netWorthRepository;

  NetWorthService(
    this._assetRepository,
    this._investmentRepository,
    this._debtRepository,
    this._netWorthRepository,
  );

  Future<NetWorth> calculateAndSaveNetWorth() async {
    final assets = await _assetRepository.getAllAssets();
    final investments = await _investmentRepository.getAllInvestments();
    final debts = await _debtRepository.getAllDebts();

    final totalAssets = assets.fold<double>(0.0, (sum, asset) => sum + asset.value) +
                        investments.fold<double>(0.0, (sum, investment) => sum + investment.currentValue);
    final totalLiabilities = debts.fold<double>(0.0, (sum, debt) => sum + debt.remainingBalance);
    final netWorth = totalAssets - totalLiabilities;

    final newNetWorthEntry = NetWorth(
      totalAssets: totalAssets,
      totalLiabilities: totalLiabilities,
      netWorth: netWorth,
      date: DateTime.now(),
    );

    await _netWorthRepository.saveNetWorth(newNetWorthEntry);
    return newNetWorthEntry;
  }

  Future<NetWorth?> getLatestNetWorth() async {
    return await _netWorthRepository.getLatestNetWorth();
  }
}
