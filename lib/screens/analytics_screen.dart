import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/app_providers.dart';
import '../models/conversation.dart';
import '../models/analytics_data.dart';
import '../core/theme.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  int _selectedPeriod = 0; // 0=Today, 1=Week, 2=Month

  @override
  Widget build(BuildContext context) {
    final analytics = ref.watch(analyticsProvider);
    final conversations = ref.watch(conversationsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final periodLabels = ['Today', 'Week', 'Month'];
    final stats = ref.read(analyticsProvider.notifier).getStatsForPeriod(_selectedPeriod);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(analyticsProvider.notifier).refresh(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Period Selector
          Row(
            children: List.generate(periodLabels.length, (index) {
              final isSelected = _selectedPeriod == index;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0 : 4,
                    right: index == periodLabels.length - 1 ? 0 : 4,
                  ),
                  child: ChoiceChip(
                    label: Text(
                      periodLabels[index],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (v) => setState(() => _selectedPeriod = index),
                    selectedColor: Theme.of(context).colorScheme.primaryContainer,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),

          // Summary Cards
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'Received',
                  value: '${stats['messagesReceived'] ?? 0}',
                  icon: Icons.download_rounded,
                  color: AppTheme.infoColor,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryCard(
                  label: 'Replied',
                  value: '${stats['repliesSent'] ?? 0}',
                  icon: Icons.check_circle_rounded,
                  color: AppTheme.successColor,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryCard(
                  label: 'Failed',
                  value: '${stats['repliesFailed'] ?? 0}',
                  icon: Icons.error_rounded,
                  color: (stats['repliesFailed'] ?? 0) > 0
                      ? AppTheme.errorColor
                      : Colors.grey,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Bar Chart
          Text(
            'MESSAGE ACTIVITY',
            style: AppTheme.sectionTitle(isDark: isDark),
          ),
          const SizedBox(height: 8),
          Container(
            height: 220,
            decoration: AppTheme.cardDecoration(isDark: isDark),
            padding: const EdgeInsets.all(16),
            child: analytics.isEmpty
                ? Center(
                    child: Text(
                      'No data yet',
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[500],
                      ),
                    ),
                  )
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: _getMaxY(analytics),
                      barGroups: _buildBarGroups(analytics),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: _getInterval(analytics),
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= analytics.length) {
                                return const SizedBox.shrink();
                              }
                              final date = DateTime.fromMillisecondsSinceEpoch(
                                analytics[value.toInt()].date,
                              );
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  DateFormat('MM/dd').format(date),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isDark
                                        ? Colors.grey[500]
                                        : Colors.grey[600],
                                  ),
                                ),
                              );
                            },
                            reservedSize: 28,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 32,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isDark
                                      ? Colors.grey[500]
                                      : Colors.grey[600],
                                ),
                              );
                            },
                          ),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            if (groupIndex >= analytics.length) {
                              return null;
                            }
                            final date = DateTime.fromMillisecondsSinceEpoch(
                              analytics[groupIndex].date,
                            );
                            return BarTooltipItem(
                              '${DateFormat('MMM dd').format(date)}\n',
                              TextStyle(
                                color: isDark ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Received: ${rod.toY.toInt()}',
                                  style: TextStyle(
                                    color: AppTheme.infoColor,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 24),

          // Top Contacts
          Text(
            'TOP CONTACTS',
            style: AppTheme.sectionTitle(isDark: isDark),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: AppTheme.cardDecoration(isDark: isDark),
            padding: const EdgeInsets.all(16),
            child: conversations.isEmpty
                ? Center(
                    child: Text(
                      'No conversations yet',
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[500],
                      ),
                    ),
                  )
                : Column(
                    children: _buildTopContacts(conversations, isDark),
                  ),
          ),
          const SizedBox(height: 24),

          // Top Apps
          Text(
            'TOP APPS',
            style: AppTheme.sectionTitle(isDark: isDark),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: AppTheme.cardDecoration(isDark: isDark),
            padding: const EdgeInsets.all(16),
            child: _buildTopApps(conversations, isDark),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  List<Widget> _buildTopContacts(List<Conversation> conversations, bool isDark) {
    final sorted = List<Conversation>.from(
      conversations.where((c) => c.messageCount > 0),
    )..sort((a, b) => b.messageCount.compareTo(a.messageCount));

    return sorted.take(5).toList().asMap().entries.map((entry) {
      final index = entry.key;
      final conv = entry.value;
      return Padding(
        padding: EdgeInsets.only(top: index == 0 ? 0 : 12),
        child: Row(
          children: [
            Container(
              width: 24,
              alignment: Alignment.center,
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? Colors.grey[500] : Colors.grey[400],
                ),
              ),
            ),
            const SizedBox(width: 12),
            CircleAvatar(
              radius: 16,
              backgroundColor:
                  AppTheme.appColor(conv.packageName).withValues(alpha: 0.2),
              child: Text(
                conv.contactName.isNotEmpty
                    ? conv.contactName[0].toUpperCase()
                    : '?',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.appColor(conv.packageName),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conv.contactName,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    conv.appName,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey[500] : Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${conv.messageCount} msgs',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildTopApps(List<Conversation> conversations, bool isDark) {
    final appCounts = <String, int>{};
    for (final conv in conversations) {
      appCounts[conv.appName] = (appCounts[conv.appName] ?? 0) + conv.messageCount;
    }

    if (appCounts.isEmpty) {
      return Center(
        child: Text(
          'No apps data yet',
          style: TextStyle(
            color: isDark ? Colors.grey[400] : Colors.grey[500],
          ),
        ),
      );
    }

    final sorted = appCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final maxCount = sorted.first.value.toDouble();

    return Column(
      children: sorted.map((entry) {
        final ratio = entry.value / maxCount;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    entry.key,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${entry.value}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 6,
                  backgroundColor:
                      isDark ? Colors.grey[800] : Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.appColor(entry.key),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  double _getMaxY(List<AnalyticsData> analytics) {
    if (analytics.isEmpty) return 10;
    final max = analytics.fold<int>(
        0, (max, a) => a.messagesReceived > max ? a.messagesReceived : max);
    return (max * 1.2).ceilToDouble();
  }

  double _getInterval(List<AnalyticsData> analytics) {
    final max = _getMaxY(analytics);
    if (max <= 10) return 2;
    if (max <= 50) return 10;
    return (max / 5).ceilToDouble();
  }

  List<BarChartGroupData> _buildBarGroups(List<AnalyticsData> analytics) {
    final now = DateTime.now();
    return List.generate(7, (index) {
      final date = DateTime(now.year, now.month, now.day - (6 - index));
      final dateKey =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final data = analytics.where((a) => a.id == dateKey).firstOrNull;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: (data?.messagesReceived ?? 0).toDouble(),
            color: AppTheme.infoColor,
            width: 18,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    });
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : color.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
