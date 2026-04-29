import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/requirement_screen.dart';
import 'screens/expense_allocation_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/reminder_screen.dart';
import 'screens/summary_screen.dart';
import 'screens/expenses_screen.dart';
import 'screens/chatbot_screen.dart';

import 'app_state.dart';
// ignore: unused_import
import 'utils/theme.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return MaterialApp(
      title: 'FinSage',
      debugShowCheckedModeBanner: false,
    
      themeMode: appState.themeMode,
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        // FIX 1: Class name corrected to match your screen
        '/signup': (context) => const SignupScreen(),
        '/requirement': (context) {
          final args = ModalRoute.of(context)!.settings.arguments;
          final name = args is String ? args : '';
          return RequirementScreen(name: name);
        },
        // FIX 2: Route name corrected to match your navigation call
        '/expense-allocation': (context) => const ExpenseAllocationScreen(),
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => const ProfileScreen(),
        // FIX 3: Removed unknown onToggle parameter
        '/settings': (context) => SettingsScreen(
              themeMode: appState.themeMode,
              onUpdateFontSize: (size) => appState.setFontSize(size),
              onUpdateCurrency: (symbol) => appState.setCurrency(symbol), onToggle: (ThemeMode ) {  }, onToggleTheme: (_) {  }, 
            ),
        '/reminder': (context) => const ReminderScreen(),
        '/summary': (context) => const SummaryScreen(),
        '/expenses': (context) => ExpensesScreen(currencySymbol: appState.currency),
        '/chatbot': (context) => const ChatbotScreen(),
      },
    );
  }
}