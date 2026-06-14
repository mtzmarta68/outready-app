import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/models/sensor_data.dart';
import '../../providers/history_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        context.read<HistoryProvider>().loadHistory());
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.historyTitle),
        actions: [
          // Range selector
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                _RangeChip(
                  label:    AppStrings.week,
                  selected: history.range == HistoryRange.week,
                  onTap:    () => history.setRange(HistoryRange.week),
                ),
                const SizedBox(width: 8),
                _RangeChip(
                  label:    AppStrings.month,
                  selected: history.range == HistoryRange.month,
                  onTap:    () => history.setRange(HistoryRange.month),
                ),
              ],
            ),
          ),
        ],
      ),
      body: history.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : history.error != null
              ? _ErrorView(
                  message: history.error!,
                  onRetry: history.loadHistory,
                )
              : history.history.isEmpty
                  ? _EmptyView()
                  : RefreshIndicator(
                      color:     AppColors.primary,
                      onRefresh: history.loadHistory,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Summary cards
                            _SummaryRow(history: history),
                            const SizedBox(height: 28),

                            // Activity score chart
                            _ChartSection(
                              title:   'Activity Score',
                              child:   _ActivityScoreChart(
                                  data: history.history),
                            ),
                            const SizedBox(height: 28),

                            // Temperature chart
                            _ChartSection(
                              title: 'Temperature (°C)',
                              child: _LineChartWidget(
                                data:  history.history,
                                getValue: (d) => d.temperature,
                                color: AppColors.primaryLight,
                              ),
                            ),
                            const SizedBox(height: 28),

                            // PM2.5 chart
                            _ChartSection(
                              title: 'PM2.5 (µg/m³)',
                              child: _LineChartWidget(
                                data:     history.history,
                                getValue: (d) => d.pm25,
                                color:    AppColors.aqModerate,
                              ),
                            ),
                            const SizedBox(height: 28),

                            // Humidity chart
                            _ChartSection(
                              title: 'Humidity (%)',
                              child: _LineChartWidget(
                                data:     history.history,
                                getValue: (d) => d.humidity,
                                color:    AppColors.accent,
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
    );
  }
}

// --- Summary row ---
class _SummaryRow extends StatelessWidget {
  final HistoryProvider history;
  const _SummaryRow({required this.history});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: 'Avg Score',
            value: history.avgActivityScore.toStringAsFixed(0),
            color: AppColors.forScore(
                history.avgActivityScore.toInt()),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            label: 'Good Days',
            value: '${history.goodDaysCount}',
            color: AppColors.aqGood,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            label: 'Avg PM2.5',
            value: history.avgPm25.toStringAsFixed(1),
            color: AppColors.forPm25(history.avgPm25),
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color  color;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color:      color,
              fontSize:   26,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color:    AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Chart section wrapper ---
class _ChartSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _ChartSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:        AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 0.5),
          ),
          child: child,
        ),
      ],
    );
  }
}

// --- Activity Score Bar Chart ---
class _ActivityScoreChart extends StatelessWidget {
  final List<SensorData> data;
  const _ActivityScoreChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final reversed = data.reversed.toList();

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          alignment:       BarChartAlignment.spaceAround,
          maxY:            100,
          barTouchData:    BarTouchData(enabled: true),
          titlesData:      FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (v, _) => Text(
                  v.toInt().toString(),
                  style: const TextStyle(
                    color:    AppColors.textHint,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i >= reversed.length) return const SizedBox();
                  final d = reversed[i].timestamp;
                  return Text(
                    '${d.month}/${d.day}',
                    style: const TextStyle(
                      color:    AppColors.textHint,
                      fontSize: 9,
                    ),
                  );
                },
              ),
            ),
            rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            getDrawingHorizontalLine: (_) => FlLine(
              color:       AppColors.border,
              strokeWidth: 0.5,
            ),
            drawVerticalLine: false,
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(
            reversed.length > 20 ? 20 : reversed.length,
            (i) {
              final score = reversed[i].activityScore;
              return BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY:   score.toDouble(),
                    color: AppColors.forScore(score),
                    width: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// --- Generic Line Chart ---
class _LineChartWidget extends StatelessWidget {
  final List<SensorData>         data;
  final double Function(SensorData) getValue;
  final Color                    color;

  const _LineChartWidget({
    required this.data,
    required this.getValue,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final reversed = data.reversed.toList();
    final spots    = List.generate(
      reversed.length > 20 ? 20 : reversed.length,
      (i) => FlSpot(i.toDouble(), getValue(reversed[i])),
    );

    if (spots.isEmpty) return const SizedBox(height: 160);

    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) - 2;
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) + 2;

    return SizedBox(
      height: 160,
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (spots) => spots.map((s) =>
                LineTooltipItem(
                  s.y.toStringAsFixed(1),
                  TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ).toList(),
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles:   true,
                reservedSize: 36,
                getTitlesWidget: (v, _) => Text(
                  v.toStringAsFixed(0),
                  style: const TextStyle(
                    color:    AppColors.textHint,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            getDrawingHorizontalLine: (_) => FlLine(
              color:       AppColors.border,
              strokeWidth: 0.5,
            ),
            drawVerticalLine: false,
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots:            spots,
              isCurved:         true,
              color:            color,
              barWidth:         2,
              dotData:          FlDotData(show: false),
              belowBarData:     BarAreaData(
                show:  true,
                color: color.withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Empty state ---
class _EmptyView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.bar_chart_outlined,
              color: AppColors.textHint, size: 64),
          const SizedBox(height: 16),
          Text(
            AppStrings.noHistory,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Data will appear here once your\nOutReady device starts recording.',
            style: TextStyle(color: AppColors.textHint, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// --- Error state ---
class _ErrorView extends StatelessWidget {
  final String    message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline,
              color: AppColors.aqUnhealthy, size: 48),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: onRetry,
            icon:  const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

// --- Range chip ---
class _RangeChip extends StatelessWidget {
  final String     label;
  final bool       selected;
  final VoidCallback onTap;

  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: 0.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color:      selected
                ? Colors.white
                : AppColors.textSecondary,
            fontSize:   13,
            fontWeight: selected
                ? FontWeight.w600
                : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}