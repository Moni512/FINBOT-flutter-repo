import 'package:flutter/material.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  final Map<String, double> _expenses = {};
  double _monthlyIncome = 0;
  bool _awaitingIncome = false;
  bool _awaitingExpense = false;
  String _currentExpenseCategory = '';

  @override
  void initState() {
    super.initState();
    _addBotMessage(
      "Hi! I'm FinBot, your expense advisor. 💰\n\n"
      "I can help you:\n"
      "• Track your expenses\n"
      "• Analyze spending patterns\n"
      "• Get budget advice\n\n"
      "Let's start! What's your monthly income?"
    );
    _awaitingIncome = true;
  }

  void _addBotMessage(String text, {List<String>? quickReplies}) {
    setState(() {
      _messages.add({
        "sender": "bot",
        "text": text,
        "quickReplies": quickReplies,
      });
    });
  }

  void _addUserMessage(String text) {
    setState(() {
      _messages.add({"sender": "user", "text": text});
    });
  }

  void _sendMessage({String? customText}) {
    final text = customText ?? _messageController.text.trim();
    if (text.isEmpty) return;

    _addUserMessage(text);
    _messageController.clear();

    Future.delayed(const Duration(milliseconds: 300), () {
      _processMessage(text.toLowerCase());
    });
  }

  void _processMessage(String message) {
    // Handle income input
    if (_awaitingIncome) {
      final income = double.tryParse(message.replaceAll(RegExp(r'[^\d.]'), ''));
      if (income != null && income > 0) {
        _monthlyIncome = income;
        _awaitingIncome = false;
        _addBotMessage(
          "Great! Your monthly income is \$${income.toStringAsFixed(2)}.\n\n"
          "Now, let's track your expenses. What would you like to do?",
          quickReplies: ["Add expense", "View summary", "Get advice"],
        );
      } else {
        _addBotMessage("Please enter a valid number for your monthly income.");
      }
      return;
    }

    // Handle expense amount input
    if (_awaitingExpense) {
      final amount = double.tryParse(message.replaceAll(RegExp(r'[^\d.]'), ''));
      if (amount != null && amount > 0) {
        _expenses[_currentExpenseCategory] = (_expenses[_currentExpenseCategory] ?? 0) + amount;
        _awaitingExpense = false;
        _addBotMessage(
          "Added \$${amount.toStringAsFixed(2)} to $_currentExpenseCategory!\n\n"
          "What would you like to do next?",
          quickReplies: ["Add expense", "View summary", "Get advice"],
        );
      } else {
        _addBotMessage("Please enter a valid amount.");
      }
      return;
    }

    // Handle commands
    if (message.contains('add') || message.contains('expense') || message.contains('track')) {
      _showExpenseCategories();
    } else if (message.contains('summary') || message.contains('view') || message.contains('show')) {
      _showSummary();
    } else if (message.contains('advice') || message.contains('help') || message.contains('tip')) {
      _giveAdvice();
    } else if (message.contains('income') || message.contains('salary')) {
      _addBotMessage("Your current monthly income is \$${_monthlyIncome.toStringAsFixed(2)}. Would you like to update it?");
      _awaitingIncome = true;
    } else if (_isExpenseCategory(message)) {
      _currentExpenseCategory = _capitalizeCategory(message);
      _awaitingExpense = true;
      _addBotMessage("How much did you spend on $_currentExpenseCategory?");
    } else {
      _addBotMessage(
        "I can help you with:\n"
        "• Adding expenses\n"
        "• Viewing summary\n"
        "• Getting financial advice\n\n"
        "What would you like to do?",
        quickReplies: ["Add expense", "View summary", "Get advice"],
      );
    }
  }

  bool _isExpenseCategory(String message) {
    final categories = ['food', 'transport', 'entertainment', 'utilities', 'shopping', 'health', 'other'];
    return categories.any((cat) => message.contains(cat));
  }

  String _capitalizeCategory(String category) {
    final cats = {
      'food': 'Food & Dining',
      'transport': 'Transportation',
      'entertainment': 'Entertainment',
      'utilities': 'Utilities',
      'shopping': 'Shopping',
      'health': 'Health',
      'other': 'Other'
    };
    
    for (var entry in cats.entries) {
      if (category.contains(entry.key)) return entry.value;
    }
    return 'Other';
  }

  void _showExpenseCategories() {
    _addBotMessage(
      "What category is this expense for?",
      quickReplies: ["Food", "Transport", "Entertainment", "Utilities", "Shopping", "Health"],
    );
  }

  void _showSummary() {
    if (_expenses.isEmpty) {
      _addBotMessage(
        "You haven't added any expenses yet. Would you like to add one?",
        quickReplies: ["Add expense"],
      );
      return;
    }

    final total = _expenses.values.reduce((a, b) => a + b);
    final remaining = _monthlyIncome - total;
    final percentSpent = (_monthlyIncome > 0) ? (total / _monthlyIncome * 100) : 0;

    String summary = "📊 Expense Summary\n\n";
    _expenses.forEach((category, amount) {
      final percent = (_monthlyIncome > 0) ? (amount / _monthlyIncome * 100) : 0;
      summary += "$category: \$${amount.toStringAsFixed(2)} (${percent.toStringAsFixed(1)}%)\n";
    });
    
    summary += "\n💰 Total spent: \$${total.toStringAsFixed(2)}\n";
    summary += "💵 Remaining: \$${remaining.toStringAsFixed(2)}\n";
    summary += "📈 Used ${percentSpent.toStringAsFixed(1)}% of income";

    _addBotMessage(summary, quickReplies: ["Get advice", "Add expense"]);
  }

  void _giveAdvice() {
    if (_expenses.isEmpty) {
      _addBotMessage(
        "Add some expenses first so I can give you personalized advice!",
        quickReplies: ["Add expense"],
      );
      return;
    }

    final total = _expenses.values.reduce((a, b) => a + b);
    final percentSpent = (_monthlyIncome > 0) ? (total / _monthlyIncome * 100) : 0;
    
    String advice = "💡 Financial Advice\n\n";

    // Overall spending advice
    if (percentSpent > 90) {
      advice += "⚠️ You're spending ${percentSpent.toStringAsFixed(1)}% of your income! Consider cutting back on non-essential expenses.\n\n";
    } else if (percentSpent > 70) {
      advice += "⚡ You're spending ${percentSpent.toStringAsFixed(1)}% of your income. Try to save at least 20-30% each month.\n\n";
    } else if (percentSpent > 50) {
      advice += "✅ Good job! You're spending ${percentSpent.toStringAsFixed(1)}% of your income, leaving room for savings.\n\n";
    } else {
      advice += "🌟 Excellent! You're only spending ${percentSpent.toStringAsFixed(1)}% of your income. Great savings rate!\n\n";
    }

    // Category-specific advice
    _expenses.forEach((category, amount) {
      final percent = (_monthlyIncome > 0) ? (amount / _monthlyIncome * 100) : 0;
      
      if (category.contains('Food') && percent > 15) {
        advice += "🍽️ Food spending is ${percent.toStringAsFixed(1)}%. Try meal prepping to save money!\n";
      } else if (category.contains('Entertainment') && percent > 10) {
        advice += "🎬 Entertainment is ${percent.toStringAsFixed(1)}%. Look for free activities or streaming bundles.\n";
      } else if (category.contains('Shopping') && percent > 10) {
        advice += "🛍️ Shopping is ${percent.toStringAsFixed(1)}%. Make a list before buying and wait 24hrs for impulse purchases.\n";
      }
    });

    if (!advice.contains('🍽️') && !advice.contains('🎬') && !advice.contains('🛍️')) {
      advice += "Keep up the balanced spending across categories!";
    }

    _addBotMessage(advice, quickReplies: ["View summary", "Add expense"]);
  }

  Widget _buildMessage(Map<String, dynamic> message) {
    final bool isUser = message["sender"] == "user";
    final List<String>? quickReplies = message["quickReplies"];

    return Column(
      crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.all(12),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            decoration: BoxDecoration(
              color: isUser ? Theme.of(context).primaryColor.withOpacity(0.8) : Colors.grey[200],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              message["text"]!,
              style: TextStyle(
                color: isUser ? Colors.white : Colors.black87,
                fontSize: 15,
              ),
            ),
          ),
        ),
        if (!isUser && quickReplies != null && quickReplies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: quickReplies.map((reply) {
                return GestureDetector(
                  onTap: () => _sendMessage(customText: reply),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).primaryColor),
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.white,
                    ),
                    child: Text(
                      reply,
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chat with FinBot"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessage(_messages[index]);
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: "Type your message...",
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _sendMessage,
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}