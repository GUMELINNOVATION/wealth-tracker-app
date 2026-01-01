// lib/features/dashboard/presentation/widgets/net_worth_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wealth_tracker/data/models/net_worth.dart';

class NetWorthChart extends StatelessWidget {
  final List<NetWorth> historicalNetWorth;

  const NetWorthChart({super.key, required this.historicalNetWorth});

  @override
  Widget build(BuildContext context) {
    if (historicalNetWorth.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No historical net worth data to display.')),
      );
    }

    final spots = historicalNetWorth.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.netWorth);
    }).toList();

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Colors.purple,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.purple.withOpacity(0.3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
