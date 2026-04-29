import 'package:flutter/material.dart';
// ignore: unused_import
import 'package:provider/provider.dart';

// ignore: unused_import
import '../app_state.dart';

class ExpenseAllocationScreen extends StatefulWidget {
  const ExpenseAllocationScreen({super.key});

  @override
  State<ExpenseAllocationScreen> createState() => _ExpenseAllocationScreenState();
}

class _ExpenseAllocationScreenState extends State<ExpenseAllocationScreen> {
  final Map<String, double> _allocations = {};

  final List<String> needsCategories = [
    'Housing',
    'Utilities',
    'Insurance',
    'Groceries',
    'Healthcare',
    'Transportation',
    'Personal Care',
  ];

  final List<String> wantsCategories = [
    'Entertainment',
    'Shopping',
    'Dining',
  ];

  final List<String> savingsCategories = [
    'Emergency',
    'Debt pay-off',
  ];

  final List<String> _otherNeeds = [];
  final List<String> _otherWants = [];
  final List<String> _otherSavings = [];

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _showAllocationDialog(String category, String section, {bool isOther = false}) {
    _amountController.clear();
    _categoryController.clear();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isOther ? 'Add New Category' : 'Allocate for $category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isOther)
                TextField(
                  controller: _categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Category Name',
                    border: OutlineInputBorder(),
                  ),
                ),
              if (isOther) const SizedBox(height: 10),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText:
                      isOther ? 'Allocation Amount (required)' : 'Allocation Amount',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (!isOther) {
                  setState(() {
                    _allocations[category] = 0.0;
                  });
                  Navigator.of(context).pop();
                } else {
                  Navigator.of(context).pop();
                }
              },
              child: Text(isOther ? 'Cancel' : 'Skip'),
            ),
            ElevatedButton(
              onPressed: () {
                final amountText = _amountController.text.trim();
                final categoryText = _categoryController.text.trim();

                if (isOther) {
                  if (categoryText.isEmpty || amountText.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Category name and amount are required.'),
                      backgroundColor: Colors.red,
                    ));
                    return;
                  }
                  final amount = double.tryParse(amountText);
                  if (amount == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Please enter a valid number for amount.'),
                      backgroundColor: Colors.red,
                    ));
                    return;
                  }

                  setState(() {
                    _allocations[categoryText] = amount;
                    if (section == 'Needs') {
                      _otherNeeds.add(categoryText);
                    } else if (section == 'Wants') {
                      _otherWants.add(categoryText);
                    } else if (section == 'Savings') {
                      _otherSavings.add(categoryText);
                    }
                  });
                  Navigator.of(context).pop();
                } else {
                  if (amountText.isNotEmpty) {
                    final amount = double.tryParse(amountText);
                    if (amount != null) {
                      setState(() {
                        _allocations[category] = amount;
                      });
                    }
                  }
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryTile(String category, String section, {bool isOther = false}) {
    final allocated = _allocations[category] ?? 0.0;
    final selected = _allocations.containsKey(category);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: selected ? Colors.green[50] : Theme.of(context).cardColor,
        border: Border.all(
          color: selected ? Colors.green : Colors.grey.shade300,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category, style: Theme.of(context).textTheme.bodyLarge),
                if (allocated > 0)
                  Text(
                    'Allocated: ₹${allocated.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.green[700]),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showAllocationDialog(category, section, isOther: isOther),
            icon: const Icon(Icons.edit, color: Colors.green),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Allocation'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Needs', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const Divider(),
            ...needsCategories.map((c) => _buildCategoryTile(c, 'Needs')),
            ..._otherNeeds.map((c) => _buildCategoryTile(c, 'Needs')),
            _buildCategoryTile('Add New...', 'Needs', isOther: true),
            const SizedBox(height: 20),
            const Text('Wants', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const Divider(),
            ...wantsCategories.map((c) => _buildCategoryTile(c, 'Wants')),
            ..._otherWants.map((c) => _buildCategoryTile(c, 'Wants')),
            _buildCategoryTile('Add New...', 'Wants', isOther: true),
            const SizedBox(height: 20),
            const Text('Savings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const Divider(),
            ...savingsCategories.map((c) => _buildCategoryTile(c, 'Savings')),
            ..._otherSavings.map((c) => _buildCategoryTile(c, 'Savings')),
            _buildCategoryTile('Add New...', 'Savings', isOther: true),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Optionally, add validation/checks here before navigating
                  Navigator.pushReplacementNamed(context, '/home');
                },
                child: const Text('Confirm'),
              ),
            )
          ],
        ),
      ),
    );
  }
}