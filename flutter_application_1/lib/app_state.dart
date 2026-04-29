import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  // User information
  String userName = 'User';
  String userEmail = '';
  String userAge = '';
  String employmentType = '';
  String userWork = '';
  String maritalStatus = '';
  String salaryType = '';

  // Financial data
  double userIncome = 0.0;

  // Optional savings goal
  double? savingsGoal;

  // Currency symbol (₹, $, etc.)
  String currency = '₹';

  // Theme (light/dark mode)
  ThemeMode themeMode = ThemeMode.light;

  // Font size for UI texts, default 16.0
  double fontSize = 16.0;

  // Expense categories - user can update them
  Map<String, List<String>> expenseCategories = {
    'Needs': [
      'Housing',
      'Utilities',
      'Insurance',
      'Groceries',
      'Healthcare',
      'Transportation',
      'Personal Care',
    ],
    'Wants': [
      'Entertainment',
      'Shopping',
      'Dining',
    ],
    'Savings': [
      'Emergency',
      'Debt pay-off',
    ],
  };

  // Authenticated user placeholder, replace with real auth logic
  dynamic currentUser;

  // Totals for expense allocations (optional use)
  double needs = 0.0;
  double wants = 0.0;
  double savings = 0.0;

  // Getter for current currency symbol (for display consistency)
  String get selectedCurrency => currency;

  // -------------------
  // Setters with notifyListeners()
  // -------------------

  void setUserName(String name) {
    userName = name;
    notifyListeners();
  }

  void setUserEmail(String email) {
    userEmail = email;
    notifyListeners();
  }

  void setUserAge(String age) {
    userAge = age;
    notifyListeners();
  }

  void setEmploymentType(String type) {
    employmentType = type;
    notifyListeners();
  }

  void setUserWork(String work) {
    userWork = work;
    notifyListeners();
  }

  void setMaritalStatus(String status) {
    maritalStatus = status;
    notifyListeners();
  }

  void setSalaryType(String type) {
    salaryType = type;
    notifyListeners();
  }

  void setUserIncome(double income) {
    userIncome = income;
    notifyListeners();
  }

  void setSavingsGoal(double goal) {
    savingsGoal = goal;
    notifyListeners();
  }

  void setCurrency(String symbol) {
    currency = symbol;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }

  void toggleThemeMode() {
    themeMode = themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setFontSize(double size) {
    fontSize = size;
    notifyListeners();
  }

  void setExpenseCategories(Map<String, List<String>> newCategories) {
    expenseCategories = newCategories;
    notifyListeners();
  }

  // Remove category from a given section, e.g., 'Needs', 'Wants', 'Savings'
  void removeCategory(String section, String category) {
    expenseCategories[section]?.remove(category);
    notifyListeners();
  }

  // Update summary allocations of needs, wants, savings - optional feature
  void updateAllocations({
    required double needsAmount,
    required double wantsAmount,
    required double savingsAmount,
  }) {
    needs = needsAmount;
    wants = wantsAmount;
    savings = savingsAmount;
    notifyListeners();
  }

  // Placeholder for saving persistent data (SharedPreferences/Firestore etc.)
  void save() {
    // Implement persistence logic here
  }

  // Optional update method for other data, such as savings goal
  void update({double? savingsGoal}) {
    if (savingsGoal != null) {
      this.savingsGoal = savingsGoal;
    }
    notifyListeners();
  }
}