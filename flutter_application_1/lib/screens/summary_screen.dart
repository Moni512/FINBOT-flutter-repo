import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    double needs = appState.needs;
    double wants = appState.wants;
    double savings = appState.savings;

    double total = (needs + wants + savings).clamp(1, double.infinity);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Summary"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Spending Breakdown (Pie Chart)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                        color: Colors.red,
                        value: needs,
                        title: "Needs ${(needs / total * 100).toStringAsFixed(1)}%"),
                    PieChartSectionData(
                        color: Colors.blue,
                        value: wants,
                        title: "Wants ${(wants / total * 100).toStringAsFixed(1)}%"),
                    PieChartSectionData(
                        color: Colors.green,
                        value: savings,
                        title: "Savings ${(savings / total * 100).toStringAsFixed(1)}%"),
                  ],
                  sectionsSpace: 2,
                  centerSpaceRadius: 30,
                ),
              ),
            ),
            const SizedBox(height: 30),

            const Text("Monthly Expense Trend (Bar Chart)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [
                      BarChartRodData(toY: needs, color: Colors.red)
                    ]),
                    BarChartGroupData(x: 1, barRods: [
                      BarChartRodData(toY: wants, color: Colors.blue)
                    ]),
                    BarChartGroupData(x: 2, barRods: [
                      BarChartRodData(toY: savings, color: Colors.green)
                    ]),
                  ],
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            switch (value.toInt()) {
                              case 0:
                                return const Text("Needs");
                              case 1:
                                return const Text("Wants");
                              case 2:
                                return const Text("Savings");
                              default:
                                return const Text("");
                            }
                          }),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),

            const Text("Savings Growth (Line Chart)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        FlSpot(0, needs / 2),
                        FlSpot(1, wants / 2),
                        FlSpot(2, savings),
                      ],
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 4,
                      dotData: FlDotData(show: true),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}