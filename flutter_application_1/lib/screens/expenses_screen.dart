import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/daily_expenses_screen.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';

class ExpensesScreen extends StatefulWidget {
  final String currencySymbol;
  const ExpensesScreen({super.key, required this.currencySymbol});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Track which category sections are expanded
  final Map<String, bool> _expandedSections = {
    'Needs': false,
    'Wants': false,
    'Savings': false,
  };

  // Amounts entered for categories on expenses side
  final Map<String, double> _categoryAmounts = {};

  // For temporary amount input
  final TextEditingController _amountController = TextEditingController();
  String? _currentCategoryForAmount;

  // Editing categories mode for allowing add/remove/edit categories (optional)
  final Map<String, TextEditingController> _categoryTextControllers = {};

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    _categoryTextControllers.values.forEach((c) => c.dispose());
    super.dispose();
  }

  void _showCalendar() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selectedDate != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DailyExpensesScreen(selectedDate: selectedDate),
        ),
      );
    }
  }

  void _toggleSectionExpanded(String section) {
    setState(() {
      _expandedSections[section] = !(_expandedSections[section] ?? false);
    });
  }

  // Show dialog to input amount for a selected category option
  void _promptAmountInput(String category) {
    _amountController.text = _categoryAmounts[category]?.toString() ?? '';
    _currentCategoryForAmount = category;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Enter amount for $category (optional)'),
        content: TextField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            prefixText: widget.currencySymbol,
            hintText: 'Amount',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _amountController.clear();
              Navigator.of(ctx).pop();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = _amountController.text.trim();
              if (val.isEmpty) {
                setState(() {
                  _categoryAmounts.remove(_currentCategoryForAmount);
                });
              } else {
                final parsed = double.tryParse(val);
                if (parsed != null && parsed >= 0) {
                  setState(() {
                    _categoryAmounts[_currentCategoryForAmount!] = parsed;
                  });
                }
              }
              _amountController.clear();
              Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableCategory(String section, List<String> categories) {
    final bool expanded = _expandedSections[section] ?? false;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          ListTile(
            title: Text(section, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            trailing: Icon(expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
            onTap: () => _toggleSectionExpanded(section),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: categories.map((cat) {
                  final amount = _categoryAmounts[cat];
                  return ListTile(
                    title: Text(cat),
                    trailing: amount != null ? Text('${widget.currencySymbol}${amount.toStringAsFixed(2)}') : null,
                    onTap: () => _promptAmountInput(cat),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  // Builds the Expenses tab view
  Widget _buildExpensesTab(AppState appState) {
    final needs = appState.expenseCategories['Needs'] ?? [];
    final wants = appState.expenseCategories['Wants'] ?? [];
    final savings = appState.expenseCategories['Savings'] ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Monthly Income: ${widget.currencySymbol}${appState.userIncome.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('Savings Goal: ${widget.currencySymbol}"25000"${(appState.savingsGoal ?? 0).toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          _buildExpandableCategory('Needs', needs),
          _buildExpandableCategory('Wants', wants),
          _buildExpandableCategory('Savings', savings),
        ],
      ),
    );
  }

  // Helper: Get allocated amount for category (entered or evenly split)
  double _getAllocatedAmountForGoal(String category, List<String> allCategories, Map<String, double> enteredAmounts,
      double remainingAmount) {
    if (enteredAmounts.containsKey(category)) {
      return enteredAmounts[category]!;
    }
    // Count how many categories have no entered amounts
    final noAmountCats = allCategories.where((c) => !enteredAmounts.containsKey(c)).length;
    if (noAmountCats == 0) return 0;
    return remainingAmount / noAmountCats;
  }

  // Builds the Goal tab view
  Widget _buildGoalsTab(AppState appState) {
    final needs = appState.expenseCategories['Needs'] ?? [];
    final wants = appState.expenseCategories['Wants'] ?? [];
    final savings = appState.expenseCategories['Savings'] ?? [];

    final totalIncome = appState.userIncome;
    final totalEntered = _categoryAmounts.values.fold(0.0, (a, b) => a + b);
    final remaining = (totalIncome - totalEntered).clamp(0.0, double.infinity);


    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Financial Goals & Allocations', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          ListTile(
            title: Text('Total Income'),
            trailing: Text('${widget.currencySymbol}${totalIncome.toStringAsFixed(2)}'),
          ),
          ListTile(
            title: Text('Total Allocated'),
            trailing: Text('${widget.currencySymbol}${totalEntered.toStringAsFixed(2)}'),
          ),
          const Divider(),
          if (totalEntered > totalIncome)
            Card(
              color: Colors.red.shade100,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Warning: Allocated expenses exceed income. Adjust your goals or income.',
                  style: TextStyle(color: Colors.red.shade900),
                ),
              ),
            ),
          Text('Needs', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ...needs.map((cat) {
            final amount = _getAllocatedAmountForGoal(cat, needs, _categoryAmounts, remaining);
            return ListTile(
              title: Text(cat),
              trailing: Text('${widget.currencySymbol}${amount.toStringAsFixed(2)}'),
            );
          }).toList(),
          const SizedBox(height: 8),
          Text('Wants', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ...wants.map((cat) {
            final amount = _getAllocatedAmountForGoal(cat, wants, _categoryAmounts, remaining);
            return ListTile(
              title: Text(cat),
              trailing: Text('${widget.currencySymbol}${amount.toStringAsFixed(2)}'),
            );
          }).toList(),
          const SizedBox(height: 8),
          Text('Savings', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ...savings.map((cat) {
            final amount = _getAllocatedAmountForGoal(cat, savings, _categoryAmounts, remaining);
            return ListTile(
              title: Text(cat),
              trailing: Text('${widget.currencySymbol}${amount.toStringAsFixed(2)}'),
            );
          }).toList(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    // Initialize savingsGoal if not present (if you saved in AppState)

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Expenses & Goals'),
          actions: [
            IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: _showCalendar,
              tooltip: 'Select Date',
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Expenses'),
              Tab(text: 'Goals'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildExpensesTab(appState),
            _buildGoalsTab(appState),
          ],
        ),
      ),
    );
  }
}