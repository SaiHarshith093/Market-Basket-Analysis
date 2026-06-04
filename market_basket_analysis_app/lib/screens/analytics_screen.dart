import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/app_state.dart';
import '../constants/app_constants.dart';
import '../widgets/analytics_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        backgroundColor: const Color(AppConstants.primaryColor),
        foregroundColor: Colors.white,
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          if (appState.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOverviewCards(appState),
                const SizedBox(height: 24),
                _buildAnalyticsCharts(appState),
                const SizedBox(height: 24),
                _buildTopAssociations(appState),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewCards(AppState appState) {
    final history = appState.analysisHistory;
    final totalTransactions = history.fold<int>(
      0, 
      (sum, analysis) => sum + analysis.totalTransactions,
    );
    final totalRules = history.fold<int>(
      0, 
      (sum, analysis) => sum + analysis.rules.length,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overview',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Analyses',
                '${history.length}',
                Icons.analytics,
                const Color(AppConstants.primaryColor),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                'Total Transactions',
                '$totalTransactions',
                Icons.shopping_cart,
                const Color(AppConstants.secondaryColor),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Rules',
                '$totalRules',
                Icons.rule,
                const Color(AppConstants.accentColor),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                'Avg Confidence',
                _calculateAvgConfidence(history),
                Icons.trending_up,
                const Color(AppConstants.successColor),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsCharts(AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Analytics Charts',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Analyses Over Time',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: AnalyticsChart(
                    data: _prepareChartData(appState.analysisHistory),
                    chartType: ChartType.line,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rules Distribution',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: AnalyticsChart(
                    data: _preparePieChartData(appState.analysisHistory),
                    chartType: ChartType.pie,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopAssociations(AppState appState) {
    final allRules = <Map<String, dynamic>>[];
    for (final analysis in appState.analysisHistory) {
      for (final rule in analysis.rules) {
        allRules.add({
          'description': rule.description,
          'confidence': rule.confidence,
          'lift': rule.lift,
          'support': rule.support,
        });
      }
    }

    // Sort by confidence
    allRules.sort((a, b) => (b['confidence'] as double).compareTo(a['confidence'] as double));
    final topRules = allRules.take(10).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Top Association Rules',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        ...topRules.map((rule) => Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(AppConstants.primaryColor),
              child: Text(
                '${(rule['confidence'] * 100).toInt()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              rule['description'],
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              'Confidence: ${(rule['confidence'] * 100).toStringAsFixed(1)}% • '
              'Lift: ${rule['lift'].toStringAsFixed(2)} • '
              'Support: ${(rule['support'] * 100).toStringAsFixed(1)}%',
            ),
            trailing: Icon(
              Icons.trending_up,
              color: rule['lift'] > 1.0 ? Colors.green : Colors.orange,
            ),
          ),
        )),
      ],
    );
  }

  List<FlSpot> _prepareChartData(List<dynamic> analyses) {
    final Map<String, int> monthlyData = {};
    
    for (final analysis in analyses) {
      final month = '${analysis.createdAt.year}-${analysis.createdAt.month.toString().padLeft(2, '0')}';
      monthlyData[month] = (monthlyData[month] ?? 0) + 1;
    }

    final sortedMonths = monthlyData.keys.toList()..sort();
    return sortedMonths.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), monthlyData[entry.value]!.toDouble());
    }).toList();
  }

  List<PieChartSectionData> _preparePieChartData(List<dynamic> analyses) {
    if (analyses.isEmpty) return [];

    final totalRules = analyses.fold<int>(0, (sum, analysis) => sum + analysis.rules.length as int);
    if (totalRules == 0) return [];

    final colors = [
      const Color(AppConstants.primaryColor),
      const Color(AppConstants.secondaryColor),
      const Color(AppConstants.accentColor),
      const Color(AppConstants.successColor),
      const Color(AppConstants.warningColor),
    ];

    return analyses.asMap().entries.map((entry) {
      final analysis = entry.value;
      final ruleCount = analysis.rules.length;
      final percentage = (ruleCount / totalRules) * 100;
      
      return PieChartSectionData(
        color: colors[entry.key % colors.length],
        value: ruleCount.toDouble(),
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 100,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  String _calculateAvgConfidence(List<dynamic> analyses) {
    if (analyses.isEmpty) return '0%';

    double totalConfidence = 0;
    int ruleCount = 0;

    for (final analysis in analyses) {
      for (final rule in analysis.rules) {
        totalConfidence += rule.confidence;
        ruleCount++;
      }
    }

    if (ruleCount == 0) return '0%';
    return '${((totalConfidence / ruleCount) * 100).toStringAsFixed(1)}%';
  }
}
