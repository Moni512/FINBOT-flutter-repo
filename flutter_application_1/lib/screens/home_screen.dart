import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import 'profile_screen.dart';
import 'settings_screen.dart';
import 'reminder_screen.dart';
import 'summary_screen.dart';
import 'expenses_screen.dart';
import 'chatbot_screen.dart';

import '../app_state.dart';
// ignore: unused_import
import '../widgets/home_icon_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final currencySymbol = appState.currency.isNotEmpty ? appState.currency : '₹';

    // Sample data for charts
    final sampleExpenses = 4500.0;
    final sampleIncome = 7000.0;
    final savings = sampleIncome - sampleExpenses;
    final pieSections = [
      PieChartSectionData(
        color: Colors.red,
        value: 50,
        title: "Needs 50%",
        radius: 45,
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
      ),
      PieChartSectionData(
        color: Colors.blue,
        value: 30,
        title: "Wants 30%",
        radius: 45,
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
      ),
      PieChartSectionData(
        color: Colors.green,
        value: 20,
        title: "Savings 20%",
        radius: 45,
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
      ),
    ];

    // For Expense Categories % Bars
    final Map<String, double> categoryPercents = {
      "Housing": 0.30,
      "Groceries": 0.15,
      "Shopping": 0.12,
      "Entertainment": 0.08,
      "Savings": 0.20,
      "Other": 0.15,
    };

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with Profile and Settings
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.blueAccent,
                              child: Text(
                                appState.userName.isNotEmpty ? appState.userName[0] : 'U',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              appState.userName.isNotEmpty ? appState.userName : 'User',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.notifications, size: 28),
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReminderScreen())),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) {
                                  var settingsScreen = SettingsScreen(
                                    themeMode: appState.themeMode,
                                    onToggleTheme: (_) {},
                                    onUpdateFontSize: (size) => appState.setFontSize(size),
                                    onUpdateCurrency: (symbol) => appState.setCurrency(symbol),
                                    onToggle: (ThemeMode _) {},
                                  );
                                  return settingsScreen;
                                },
                              ),
                            ),
                            child: CircleAvatar(
                              backgroundColor: Colors.grey[400],
                              child: const Icon(Icons.settings, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Dashboard summary
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text("Live Expense", style: TextStyle(fontSize: 14)),
                          Text(
                            "$currencySymbol${sampleExpenses.toStringAsFixed(0)}",
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text("Total Income", style: TextStyle(fontSize: 14)),
                          Text(
                            "$currencySymbol${sampleIncome.toStringAsFixed(0)}",
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 30, thickness: 1),
                  // Interactive row: Summary & Reports
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SummaryScreen())),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Icon(Icons.summarize, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          "Summary & Reports",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Charts (Pie, Bar, Line using fl_chart)
                  Container(
                    height: 220,
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        // Pie Chart
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              children: [
                                const Text('Spending (Pie)', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Expanded(
                                  child: PieChart(
                                    PieChartData(
                                      sections: pieSections,
                                      centerSpaceRadius: 20,
                                      sectionsSpace: 2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Bar Chart
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              children: [
                                const Text('Trend (Bar)', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Expanded(
                                  child: BarChart(
                                    BarChartData(
                                      barGroups: [
                                        BarChartGroupData(x: 0, barRods: [
                                          BarChartRodData(toY: 3500, color: Colors.red)
                                        ]),
                                        BarChartGroupData(x: 1, barRods: [
                                          BarChartRodData(toY: 1400, color: Colors.blue)
                                        ]),
                                        BarChartGroupData(x: 2, barRods: [
                                          BarChartRodData(toY: 2100, color: Colors.green)
                                        ]),
                                      ],
                                      titlesData: FlTitlesData(
                                        show: false,
                                      ),
                                      gridData: FlGridData(show: false),
                                      borderData: FlBorderData(show: false),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Line Chart
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              children: [
                                const Text('Savings (Line)', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Expanded(
                                  child: LineChart(
                                    LineChartData(
                                      lineBarsData: [
                                        LineChartBarData(
                                          spots: [
                                            const FlSpot(0, 1000),
                                            const FlSpot(1, 1200),
                                            FlSpot(2, savings),
                                          ],
                                          isCurved: true,
                                          color: Colors.green,
                                          barWidth: 3,
                                          dotData: FlDotData(show: true),
                                        )
                                      ],
                                      titlesData: FlTitlesData(show: false),
                                      gridData: FlGridData(show: false),
                                      borderData: FlBorderData(show: false),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Expense Categories % Bars
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Expense Categories % Bars", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        ...categoryPercents.entries.map((entry) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 80,
                                    child: Text(entry.key, style: const TextStyle(fontSize: 13)),
                                  ),
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        Container(
                                          height: 14,
                                          decoration: BoxDecoration(
                                            color: Colors.grey[300],
                                            borderRadius: BorderRadius.circular(7),
                                          ),
                                        ),
                                        FractionallySizedBox(
                                          widthFactor: entry.value,
                                          child: Container(
                                            height: 14,
                                            decoration: BoxDecoration(
                                              color: Colors.blue,
                                              borderRadius: BorderRadius.circular(7),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text('${(entry.value * 100).toStringAsFixed(0)}%'),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  // Savings indicator - sample static value
                  Center(
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Image.asset("assets/pot.png", height: 150),
                        Positioned(
                          top: 10,
                          child: Text(
                            "💰 Live Savings: $currencySymbol${savings.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
            // Floating buttons for Chatbot and Expenses
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton(
                backgroundColor: Colors.purple,
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatbotScreen())),
                child: const Icon(Icons.chat),
              ),
            ),
            Positioned(
              bottom: 20,
              left: 20,
              child: FloatingActionButton(
                backgroundColor: Colors.red,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ExpensesScreen(currencySymbol: currencySymbol)),
                ),
                child: const Icon(Icons.money),
              ),
            ),
          ],
        ),
      ),
    );
  }
}