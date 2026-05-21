import 'package:app/core/app_themes.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class NetFlowLineChart extends StatefulWidget {
  const NetFlowLineChart({super.key});

  @override
  NetFlowLineChartState createState() => NetFlowLineChartState();
}

class NetFlowLineChartState extends State<NetFlowLineChart> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: EdgeInsets.only(top: 10, right: 10, left: 5),
      decoration: BoxDecoration(
        border: BoxBorder.all(width: 1),
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: LineChart(
        LineChartData(
          minX: 1,
          maxX: 31,
          minY: 0,
          maxY: 2000,

          //* Axis values
          titlesData: const FlTitlesData(
            show: true,
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 36),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 36),
            ),
          ),

          //* Chart Borders
          borderData: FlBorderData(
            show: true,
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 1,
              ),
              left: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 1,
              ),
            ),
          ),

          //* Data lines
          lineBarsData: [
            //* Positive net flow
            LineChartBarData(
              spots: const [
                FlSpot(1, 500),
                FlSpot(10, 800),
                FlSpot(20, 1200),
                FlSpot(31, 1500),
              ],
              isCurved: true,
              color: IndicatorColors.positiveFlowColor,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: IndicatorColors.positiveFlowColor.withValues(alpha: 0.1),
              ),
            ),

            //* Negative net flow
            LineChartBarData(
              spots: const [
                FlSpot(1, 200),
                FlSpot(10, 600),
                FlSpot(20, 400),
                FlSpot(31, 900),
              ],
              isCurved: true,
              color: IndicatorColors.negativeFlowColor,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: IndicatorColors.negativeFlowColor.withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
        duration: Duration(milliseconds: 150),
        curve: Curves.linear,
      ),
    );
  }
}
