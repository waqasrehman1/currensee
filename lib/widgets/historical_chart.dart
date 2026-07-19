import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../services/currency_service.dart';
import '../utils/constants.dart';

class HistoricalChart extends StatefulWidget {
  final String fromCurrency;
  final String toCurrency;
  final int days;

  const HistoricalChart({
    super.key,
    required this.fromCurrency,
    required this.toCurrency,
    this.days = 7,
  });

  @override
  State<HistoricalChart> createState() => _HistoricalChartState();
}

class _HistoricalChartState extends State<HistoricalChart> {
  final CurrencyService _currencyService = CurrencyService();
  bool _isLoading = true;
  Map<String, double> _historicalData = {};

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void didUpdateWidget(HistoricalChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fromCurrency != widget.fromCurrency ||
        oldWidget.toCurrency != widget.toCurrency ||
        oldWidget.days != widget.days) {
      _fetchData();
    }
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    final data = await _currencyService.getHistoricalRates(
      widget.fromCurrency,
      widget.toCurrency,
      days: widget.days,
    );
    if (mounted) {
      setState(() {
        _historicalData = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_historicalData.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('Historical data unavailable.')),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Process data for chart
    final dates = _historicalData.keys.toList()..sort();
    
    // Check if we have enough data points to draw a chart
    if (dates.length < 2) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('Not enough data points.')),
      );
    }

    double minY = double.infinity;
    double maxY = double.negativeInfinity;
    
    final spots = <FlSpot>[];
    for (int i = 0; i < dates.length; i++) {
      final rate = _historicalData[dates[i]]!;
      if (rate < minY) minY = rate;
      if (rate > maxY) maxY = rate;
      spots.add(FlSpot(i.toDouble(), rate));
    }

    // Add some padding to Y axis
    final yRange = maxY - minY;
    final padding = yRange == 0 ? 0.01 : (yRange * 0.2);
    minY -= padding;
    maxY += padding;

    return Container(
      height: 220,
      padding: const EdgeInsets.only(right: 16, left: 0, top: 16, bottom: 0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
            child: Text(
              'Past ${widget.days} Days Trend',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index == 0 || index == dates.length - 1 || index == (dates.length / 2).floor()) {
                          if (index >= 0 && index < dates.length) {
                            final date = DateTime.parse(dates[index]);
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                DateFormat('MMM d').format(date),
                                style: const TextStyle(fontSize: 10, color: Colors.grey),
                              ),
                            );
                          }
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Text(
                            value.toStringAsFixed(2),
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                            textAlign: TextAlign.right,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (dates.length - 1).toDouble(),
                minY: minY,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppConstants.primaryColor,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppConstants.primaryColor.withValues(alpha: 0.1),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final date = dates[spot.x.toInt()];
                        return LineTooltipItem(
                          '${DateTime.parse(date).day} ${DateFormat('MMM').format(DateTime.parse(date))}\n${spot.y.toStringAsFixed(4)}',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
