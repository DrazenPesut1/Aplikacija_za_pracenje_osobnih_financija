import 'package:app/core/app_formatters.dart';
import 'package:app/features/analytics/analytics_controller.dart';
import 'package:app/features/transactions/enums/TransactionPeriod.dart';
import 'package:app/features/transactions/widgets/CalendarModal.dart';
import 'package:auto_route/auto_route.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

@RoutePage()
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _analyticsController = AnalyticsController();

  TransactionPeriod _selectedPeriod = TransactionPeriod.month;
  List<DateTime> _selectedRange = [];
  List<Map<String, dynamic>> _netFlow = [];
  List<Map<String, dynamic>> _categoryBreakdown = [];
  List<Map<String, dynamic>> _budgetBreakdown = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedRange = [DateTime(now.year, now.month, 1), DateTime(now.year, now.month + 1, 0)];
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final netFlow = await _analyticsController.getNetFlow(
        startDate: _selectedRange[0],
        endDate: _selectedRange[1],
      );
      final categoryBreakdown = await _analyticsController.getCategoryBreakdown(
        startDate: _selectedRange[0],
        endDate: _selectedRange[1],
      );
      final budgetBreakdown = await _analyticsController.getBudgetBreakdown(
        startDate: _selectedRange[0],
        endDate: _selectedRange[1],
      );
      if (!mounted) return;
      setState(() {
        _netFlow = List<Map<String, dynamic>>.from(netFlow);
        _categoryBreakdown = List<Map<String, dynamic>>.from(categoryBreakdown);
        _budgetBreakdown = List<Map<String, dynamic>>.from(budgetBreakdown);
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading analytics: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _showCalendarModal(BuildContext context) async {
    final Map<String, dynamic>? result = await showGeneralDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: true,
      barrierLabel: "DateFilterModal",
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim1, anim2, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1),
            end: const Offset(0, 0),
          ).animate(CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic)),
          child: Align(
            alignment: Alignment.topCenter,
            child: Material(
              elevation: 8,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(25)),
              clipBehavior: Clip.antiAlias,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + kToolbarHeight,
                  left: 20,
                  right: 20,
                  bottom: 20,
                ),
                width: double.infinity,
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface),
                child: CalendarModal(
                  initialPeriod: _selectedPeriod,
                  initialRange: _selectedRange,
                ),
              ),
            ),
          ),
        );
      },
    );

    if (result != null) {
      setState(() {
        _selectedPeriod = result['period'];
        _selectedRange = result['range'];
      });
      await _loadData();
    }
  }

  String _getFormattedRange() {
    String start = AppFormatters.date(_selectedRange[0]);
    if (_selectedRange.length > 1) {
      String end = AppFormatters.date(_selectedRange[1]);
      return "$start - $end";
    }
    return "$start - $start";
  }

  Future<void> _filterRangePrevious() async {
    if (_isLoading) return;
    setState(() {
      if (_selectedPeriod == TransactionPeriod.today) {
        _selectedPeriod = TransactionPeriod.yesterday;
        _selectedRange = [
          _selectedRange[0].subtract(const Duration(days: 1)),
          _selectedRange[0].subtract(const Duration(days: 1)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.yesterday) {
        _selectedPeriod = TransactionPeriod.custom;
        _selectedRange = [
          _selectedRange[0].subtract(const Duration(days: 1)),
          _selectedRange[0].subtract(const Duration(days: 1)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.week) {
        _selectedRange = [
          _selectedRange[0].subtract(const Duration(days: 8)),
          _selectedRange[1].subtract(const Duration(days: 8)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.month) {
        _selectedRange = [
          DateTime(_selectedRange[0].year, _selectedRange[0].month - 1, 1),
          DateTime(_selectedRange[0].year, _selectedRange[0].month, 0),
        ];
      } else if (_selectedPeriod == TransactionPeriod.year) {
        _selectedRange = [
          DateTime(_selectedRange[0].year - 1, 1, 1),
          DateTime(_selectedRange[0].year - 1, 12, 31),
        ];
      } else if (_selectedPeriod == TransactionPeriod.custom) {
        final int daySpan = _selectedRange[1].difference(_selectedRange[0]).inDays + 1;
        final Duration offset = Duration(days: daySpan);
        _selectedRange = [
          _selectedRange[0].subtract(offset),
          _selectedRange[1].subtract(offset),
        ];
      }
    });
    await _loadData();
  }

  Future<void> _filterRangeNext() async {
    if (_isLoading) return;
    setState(() {
      if (_selectedPeriod == TransactionPeriod.today) {
        _selectedPeriod = TransactionPeriod.custom;
        _selectedRange = [
          _selectedRange[0].add(const Duration(days: 1)),
          _selectedRange[0].add(const Duration(days: 1)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.yesterday) {
        _selectedPeriod = TransactionPeriod.today;
        _selectedRange = [
          _selectedRange[0].add(const Duration(days: 1)),
          _selectedRange[0].add(const Duration(days: 1)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.week) {
        _selectedRange = [
          _selectedRange[0].add(const Duration(days: 8)),
          _selectedRange[1].add(const Duration(days: 8)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.month) {
        _selectedRange = [
          DateTime(_selectedRange[0].year, _selectedRange[0].month + 1, 1),
          DateTime(_selectedRange[0].year, _selectedRange[0].month + 2, 0),
        ];
      } else if (_selectedPeriod == TransactionPeriod.year) {
        _selectedRange = [
          DateTime(_selectedRange[0].year + 1, 1, 1),
          DateTime(_selectedRange[0].year + 1, 12, 31),
        ];
      } else if (_selectedPeriod == TransactionPeriod.custom) {
        final int daySpan = _selectedRange[1].difference(_selectedRange[0]).inDays + 1;
        final Duration offset = Duration(days: daySpan);
        _selectedRange = [
          _selectedRange[0].add(offset),
          _selectedRange[1].add(offset),
        ];
      }
    });
    await _loadData();
  }

  // ── Net Flow ──────────────────────────────────────────────

  double get _maxAbs {
    if (_netFlow.isEmpty) return 100;
    final values = _netFlow.map((e) => (e['net'] as num).toDouble().abs());
    final max = values.reduce((a, b) => a > b ? a : b);
    return max == 0 ? 100 : max * 1.2;
  }

  List<FlSpot> _buildPositiveSpots() {
    return _netFlow.asMap().entries.map((entry) {
      final val = (entry.value['net'] as num).toDouble();
      return FlSpot(entry.key.toDouble(), val > 0 ? val : 0);
    }).toList();
  }

  List<FlSpot> _buildNegativeSpots() {
    return _netFlow.asMap().entries.map((entry) {
      final val = (entry.value['net'] as num).toDouble();
      return FlSpot(entry.key.toDouble(), val < 0 ? val : 0);
    }).toList();
  }

  String _formatBottomLabel(int index) {
    if (index < 0 || index >= _netFlow.length) return '';
    final date = _netFlow[index]['date'] as String;
    if (_selectedPeriod == TransactionPeriod.year) {
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final month = int.parse(date.split('-')[1]);
      return months[month - 1];
    }
    final parts = date.split('-');
    return "${parts[2]}/${parts[1]}";
  }

  Widget _buildBottomLabel(double value, TitleMeta meta) {
    final index = value.toInt();
    if (value != value.roundToDouble()) return const SizedBox.shrink();
    if (index < 0 || index >= _netFlow.length) return const SizedBox.shrink();

    if (_selectedPeriod == TransactionPeriod.month) {
      final lastIndex = _netFlow.length - 1;
      if (index != 0 && index != 9 && index != 19 && index != lastIndex) {
        return const SizedBox.shrink();
      }
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        _formatBottomLabel(index),
        style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
      ),
    );
  }

  // ── Pie Chart ─────────────────────────────────────────────

  final List<Color> _pieColors = [
    Color(0xFF3B82F6), Color(0xFFEF4444), Color(0xFF10B981),
    Color(0xFFF59E0B), Color(0xFF8B5CF6), Color(0xFFEC4899),
    Color(0xFF14B8A6), Color(0xFFF97316),
  ];

  List<PieChartSectionData> _buildPieSections() {
    return _categoryBreakdown.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      final value = (item['total'] as num).toDouble();
      return PieChartSectionData(
        value: value,
        color: _pieColors[index % _pieColors.length],
        title: "",
        radius: 60,
      );
    }).toList();
  }

  // ── Budget ────────────────────────────────────────────────

  List<Map<String, dynamic>> get _filteredBudgets =>
      _budgetBreakdown.where((item) =>
          (item['spent'] as num).toDouble() > 0 ||
          (item['limit'] as num).toDouble() > 0
      ).toList();

  // ── Build ─────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final totalCategorySpend = _categoryBreakdown.fold(
      0.0, (sum, e) => sum + (e['total'] as num).toDouble(),
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.router.pop(),
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 24,
              color: Theme.of(context).colorScheme.primary),
        ),
        title: const Text("Analytics"),
        centerTitle: true,
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(25, 20, 25, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([

                // ── Date Filter Row ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: _filterRangePrevious,
                      icon: Icon(Icons.chevron_left,
                          color: Theme.of(context).colorScheme.primary),
                    ),
                    GestureDetector(
                      onTap: () => _showCalendarModal(context),
                      child: Row(
                        children: [
                          Text(
                            _selectedRange.isNotEmpty ? _getFormattedRange() : "",
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(Icons.calendar_today,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _filterRangeNext,
                      icon: Icon(Icons.chevron_right,
                          color: Theme.of(context).colorScheme.primary),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // ── Net Flow Chart ──
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Net Flow",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(width: 12, height: 12,
                              decoration: BoxDecoration(color: Colors.green.shade500, shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          Text("Income", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                          const SizedBox(width: 12),
                          Container(width: 12, height: 12,
                              decoration: BoxDecoration(color: Colors.red.shade400, shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          Text("Expense", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 220,
                        child: _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : _netFlow.isEmpty
                                ? const Center(child: Text("No data for this period"))
                                : LineChart(LineChartData(
                                    minY: -_maxAbs,
                                    maxY: _maxAbs,
                                    gridData: FlGridData(
                                      show: true,
                                      drawVerticalLine: false,
                                      horizontalInterval: _maxAbs / 2,
                                      getDrawingHorizontalLine: (value) => FlLine(
                                        color: value == 0 ? Colors.grey.shade600 : Colors.grey.shade400,
                                        strokeWidth: value == 0 ? 1.5 : 1,
                                      ),
                                    ),
                                    borderData: FlBorderData(show: false),
                                    titlesData: FlTitlesData(
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 50,
                                          interval: _maxAbs / 2,
                                          getTitlesWidget: (value, meta) {
                                            if (value == 0) return const SizedBox.shrink();
                                            return Text("€${value.toInt()}",
                                                style: TextStyle(fontSize: 10, color: Colors.grey.shade600));
                                          },
                                        ),
                                      ),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          interval: 1,
                                          getTitlesWidget: _buildBottomLabel,
                                        ),
                                      ),
                                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    ),
                                    lineBarsData: [
                                      LineChartBarData(
                                        spots: _buildPositiveSpots(),
                                        isCurved: true,
                                        color: Colors.green.shade500,
                                        barWidth: 3,
                                        dotData: const FlDotData(show: false),
                                        belowBarData: BarAreaData(
                                          show: true,
                                          color: Colors.green.shade500.withOpacity(0.15),
                                        ),
                                      ),
                                      LineChartBarData(
                                        spots: _buildNegativeSpots(),
                                        isCurved: true,
                                        color: Colors.red.shade400,
                                        barWidth: 3,
                                        dotData: const FlDotData(show: false),
                                        aboveBarData: BarAreaData(
                                          show: true,
                                          color: Colors.red.shade400.withOpacity(0.15),
                                        ),
                                      ),
                                    ],
                                    lineTouchData: LineTouchData(
                                      touchTooltipData: LineTouchTooltipData(
                                        getTooltipItems: (spots) => spots.map((spot) {
                                          final index = spot.x.toInt();
                                          final date = index < _netFlow.length
                                              ? _netFlow[index]['date'] : '';
                                          return LineTooltipItem(
                                            "$date\n€${spot.y.toStringAsFixed(2)}",
                                            const TextStyle(color: Colors.white, fontSize: 12),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  )),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Pie Chart ──
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Spending by Category",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _categoryBreakdown.isEmpty
                              ? const Center(child: Text("No expense data for this period"))
                              : Column(
                                  children: [
                                    SizedBox(
                                      height: 160,
                                      child: PieChart(PieChartData(
                                        sections: _buildPieSections(),
                                        sectionsSpace: 2,
                                        centerSpaceRadius: 30,
                                      )),
                                    ),
                                    const SizedBox(height: 20),
                                    Column(
                                      children: _categoryBreakdown.asMap().entries.map((entry) {
                                        final index = entry.key;
                                        final item = entry.value;
                                        final percent = totalCategorySpend > 0
                                            ? (item['total'] as num).toDouble() / totalCategorySpend * 100
                                            : 0.0;
                                        return Padding(
                                          padding: const EdgeInsets.only(bottom: 10),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 10, height: 10,
                                                decoration: BoxDecoration(
                                                  color: _pieColors[index % _pieColors.length],
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(item['category'],
                                                    style: const TextStyle(fontSize: 13)),
                                              ),
                                              const SizedBox(width: 8),
                                              Text("${percent.toStringAsFixed(0)}%",
                                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                              const SizedBox(width: 8),
                                              Text("€${(item['total'] as num).toStringAsFixed(2)}",
                                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Budget Bar Chart ──
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Budget vs Spent",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(width: 10, height: 10,
                              decoration: BoxDecoration(color: Colors.blue.shade400, shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          Text("Limit", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                          const SizedBox(width: 12),
                          Container(width: 10, height: 10,
                              decoration: BoxDecoration(color: Colors.red.shade400, shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          Text("Spent", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _filteredBudgets.isEmpty
                              ? const Center(child: Text("No budget data for this period"))
                              : SizedBox(
                                  height: _filteredBudgets.length * 56.0,
                                  child: BarChart(BarChartData(
                                    alignment: BarChartAlignment.spaceAround,
                                    barTouchData: BarTouchData(
                                      touchTooltipData: BarTouchTooltipData(
                                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                          final item = _filteredBudgets[groupIndex];
                                          final label = rodIndex == 0 ? "Limit" : "Spent";
                                          return BarTooltipItem(
                                            "${item['category']}\n$label: €${rod.toY.toStringAsFixed(2)}",
                                            const TextStyle(color: Colors.white, fontSize: 12),
                                          );
                                        },
                                      ),
                                    ),
                                    titlesData: FlTitlesData(
                                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget: (value, meta) {
                                            final index = value.toInt();
                                            if (index < 0 || index >= _filteredBudgets.length) {
                                              return const SizedBox.shrink();
                                            }
                                            final name = _filteredBudgets[index]['category'] as String;
                                            final truncated = name.length > 6
                                                ? "${name.substring(0, 6)}..."
                                                : name;
                                            return Padding(
                                              padding: const EdgeInsets.only(top: 6),
                                              child: Text(truncated,
                                                  style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    borderData: FlBorderData(show: false),
                                    gridData: FlGridData(
                                      show: true,
                                      drawVerticalLine: false,
                                      getDrawingHorizontalLine: (value) =>
                                          FlLine(color: Colors.grey.shade400, strokeWidth: 1),
                                    ),
                                    barGroups: _filteredBudgets.asMap().entries.map((entry) {
                                      final index = entry.key;
                                      final item = entry.value;
                                      final spent = (item['spent'] as num).toDouble();
                                      final limit = (item['limit'] as num).toDouble();
                                      final isOverBudget = limit > 0 && spent > limit;
                                      return BarChartGroupData(
                                        x: index,
                                        barRods: [
                                          if (limit > 0)
                                            BarChartRodData(
                                              toY: limit,
                                              color: Colors.blue.shade400,
                                              width: 12,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          BarChartRodData(
                                            toY: spent,
                                            color: isOverBudget
                                                ? Colors.red.shade600
                                                : Colors.red.shade400,
                                            width: 12,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                        ],
                                      );
                                    }).toList(),
                                  )),
                                ),
                    ],
                  ),
                ),

              ]),
            ),
          ),
        ],
      ),
    );
  }
}