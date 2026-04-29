import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../app_state.dart';

class DailyExpensesScreen extends StatefulWidget {
  final DateTime selectedDate;
  const DailyExpensesScreen({super.key, required this.selectedDate});

  @override
  State<DailyExpensesScreen> createState() => _DailyExpensesScreenState();
}

class _DailyExpensesScreenState extends State<DailyExpensesScreen> {
  final TextEditingController _extraIncomeController = TextEditingController();
  final TextEditingController _expenseAmountController = TextEditingController();
  String? _selectedCategory;
  double _balance = 0.0;
  List<Map<String, dynamic>> _transactions = [];

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  @override
  void dispose() {
    _extraIncomeController.dispose();
    _expenseAmountController.dispose();
    super.dispose();
  }

  void _loadTransactions() async {
    final appState = context.read<AppState>();
    final userId = appState.currentUser?.uid;
    if (userId == null) return;

    final String dateId = '${widget.selectedDate.year}-${widget.selectedDate.month}-${widget.selectedDate.day}';

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('daily_expenses')
        .doc(dateId);

    try {
      final snapshot = await docRef.get();
      if (snapshot.exists) {
        final data = snapshot.data()!;
        setState(() {
          _transactions = List<Map<String, dynamic>>.from(data['transactions'] ?? []);
          _updateBalance();
        });
      }
    } catch (e) {
      print('Failed to load transactions: $e');
    }
  }

  void _saveTransactions() async {
    final appState = context.read<AppState>();
    final userId = appState.currentUser?.uid;
    if (userId == null) return;

    final String dateId = '${widget.selectedDate.year}-${widget.selectedDate.month}-${widget.selectedDate.day}';

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('daily_expenses')
        .doc(dateId);

    await docRef.set({
      'transactions': _transactions,
      'date': widget.selectedDate.toIso8601String(),
    }, SetOptions(merge: true));
  }

  void _addIncome() {
    final amt = double.tryParse(_extraIncomeController.text);
    if (amt != null && amt > 0) {
      setState(() {
        _transactions.add({
          'type': 'income',
          'amount': amt,
          'category': 'Extra Earnings',
          'timestamp': DateTime.now().toIso8601String(),
        });
        _extraIncomeController.clear();
        _updateBalance();
        _saveTransactions();
      });
    }
  }

  void _addExpense() {
    final amt = double.tryParse(_expenseAmountController.text);
    if (amt != null && amt > 0 && _selectedCategory != null) {
      setState(() {
        _transactions.add({
          'type': 'expense',
          'amount': amt,
          'category': _selectedCategory!,
          'timestamp': DateTime.now().toIso8601String(),
        });
        _expenseAmountController.clear();
        _selectedCategory = null;
        _updateBalance();
        _saveTransactions();
      });
    }
  }

  void _updateBalance() {
    final appState = context.read<AppState>();
    double income = appState.userIncome;
    double extraIncome = 0.0;
    double expenses = 0.0;

    for (var tr in _transactions) {
      if (tr['type'] == 'income') {
        extraIncome += (tr['amount'] ?? 0).toDouble();
      } else if (tr['type'] == 'expense') {
        expenses += (tr['amount'] ?? 0).toDouble();
      }
    }

    setState(() {
      _balance = income + extraIncome - expenses;
    });
  }
  String getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  String formatDate(DateTime date) {
    return '${date.day} ${getMonthName(date.month)} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: Text(formatDate(widget.selectedDate)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBalanceCard(appState),
            const SizedBox(height: 20),
            _buildIncomeInput(appState),
            const SizedBox(height: 20),
            _buildExpenseInput([
      ...?appState.expenseCategories['Needs'],
      ...?appState.expenseCategories['Wants'],
      ...?appState.expenseCategories['Savings']
    ], appState),
            const SizedBox(height: 20),
            _buildTransactionList(appState),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(AppState appState) {
    final currency = appState.selectedCurrency;
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Balance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              '$currency${_balance.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: _balance >= 0 ? Colors.green : Colors.red,
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeInput(AppState appState) {
    final currency = appState.selectedCurrency;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Monthly Income: $currency${appState.userIncome.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _extraIncomeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Add Extra Earnings',
                  prefixText: currency,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: _addIncome,
              child: const Text('Add'),
            )
          ],
        )
      ],
    );
  }

  Widget _buildExpenseInput(List<String> categories, AppState appState) {
    final currency = appState.selectedCurrency;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Record Expense', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            labelText: 'Select Category',
            border: OutlineInputBorder(),
          ),
          value: _selectedCategory,
          items: categories
              .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
              .toList(),
          onChanged: (val) => setState(() => _selectedCategory = val),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _expenseAmountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixText: currency,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: _addExpense,
              child: const Text('Record'),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildTransactionList(AppState appState) {
    final currency = appState.selectedCurrency;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Transactions', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        ..._transactions.reversed.map((tx) {
          final isExpense = tx['type'] == 'expense';
          final amount = tx['amount']?.toDouble() ?? 0.0;
          final category = tx['category'] ?? '';
          return ListTile(
            leading: Icon(
              isExpense ? Icons.arrow_downward : Icons.arrow_upward,
              color: isExpense ? Colors.red : Colors.green,
            ),
            title: Text(category),
            trailing: Text(
              '${isExpense ? '-' : '+'}$currency${amount.toStringAsFixed(2)}',
              style: TextStyle(color: isExpense ? Colors.red : Colors.green),
            ),
          );
        }),
      ],
    );
  }
}