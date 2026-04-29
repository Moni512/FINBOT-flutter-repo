import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final void Function(ThemeMode) onToggle;
  final void Function(double) onUpdateFontSize;
  final void Function(String) onUpdateCurrency;

  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onToggle,
    required this.onUpdateFontSize,
    required this.onUpdateCurrency, required Null Function(dynamic _) onToggleTheme,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsOn = true;

  String _selectedLanguage = 'English';
  String _selectedCurrency = 'Rupees (₹)';
  String _selectedFontSize = 'Medium';

  final Map<String, double> _fontSizeMap = {
    'Small': 14.0,
    'Medium': 16.0,
    'Large': 18.0,
  };

  final Map<String, String> _currencyMap = {
    'Rupees (₹)': '₹',
    'Dollars (\$)': '\$',
    'Euros (€)': '€',
    'Yen (¥)': '¥',
  };

  void _showSimpleDialog(String title, List<Widget> children) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () {
                widget.onToggle(ThemeMode.light);
                Navigator.of(context).pop();
              },
              child: const Text('Light'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                widget.onToggle(ThemeMode.dark);
                Navigator.of(context).pop();
              },
              child: const Text('Dark'),
            ),
          ],
        ),
      ),
    );
  }

  void _showFontSizeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Font Size'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _fontSizeMap.entries.map((entry) {
            return ElevatedButton(
              onPressed: () {
                setState(() {
                  _selectedFontSize = entry.key;
                });
                widget.onUpdateFontSize(entry.value);
                Navigator.of(context).pop();
              },
              child: Text(entry.key),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showCurrencyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Currency'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _currencyMap.entries.map((entry) {
            return ElevatedButton(
              onPressed: () {
                setState(() {
                  _selectedCurrency = entry.key;
                });
                widget.onUpdateCurrency(entry.value);
                Navigator.of(context).pop();
              },
              child: Text(entry.key),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showFeedbackDialog() {
    final feedbackController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Feedback'),
        content: TextField(
          controller: feedbackController,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Write your feedback here',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (feedbackController.text.trim().split(' ').length >= 10) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Thank you for your feedback!')),
                );
                Navigator.of(context).pop();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please write at least 10 words.')),
                );
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.color_lens),
              title: const Text('Theme'),
              trailing: Text(widget.themeMode == ThemeMode.light ? 'Light' : 'Dark'),
              onTap: _showThemeDialog,
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Language'),
              trailing: Text(_selectedLanguage),
              onTap: () {
                _showSimpleDialog('Select Language', [
                  ElevatedButton(
                    onPressed: () => setState(() => _selectedLanguage = 'English'),
                    child: const Text('English'),
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => _selectedLanguage = 'Telugu'),
                    child: const Text('Telugu'),
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => _selectedLanguage = 'Tamil'),
                    child: const Text('Tamil'),
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => _selectedLanguage = 'Hindi'),
                    child: const Text('Hindi'),
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => _selectedLanguage = 'Kannada'),
                    child: const Text('Kannada'),
                  ),
                ]);
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notifications'),
              trailing: Switch(
                value: _notificationsOn,
                onChanged: (value) {
                  setState(() {
                    _notificationsOn = value;
                  });
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.attach_money),
              title: const Text('Currency'),
              trailing: Text(_selectedCurrency),
              onTap: _showCurrencyDialog,
            ),
            ListTile(
              leading: const Icon(Icons.text_fields),
              title: const Text('Font Size'),
              trailing: Text(_selectedFontSize),
              onTap: _showFontSizeDialog,
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever),
              title: const Text('Delete All Data'),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Confirm'),
                    content: const Text('Are you sure you want to delete all data?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('No'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          // TODO: Add data deletion logic here
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('All data deleted')),
                          );
                          Navigator.of(context).pop();
                        },
                        child: const Text('Yes'),
                      ),
                    ],
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.article),
              title: const Text('Terms of Use'),
              onTap: () {
                _showSimpleDialog('Terms of Use', [
                  const Text(
                    'By using this application, you agree to the terms of use. The app is provided "as is" with no warranty.',
                    style: TextStyle(fontSize: 14),
                  ),
                ]);
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip),
              title: const Text('Privacy Policy'),
              onTap: () {
                _showSimpleDialog('Privacy Policy', [
                  const Text(
                    'Your data privacy is important to us. We ensure this app follows strict data protection policies.',
                    style: TextStyle(fontSize: 14),
                  ),
                ]);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('About Us'),
              onTap: () {
                _showSimpleDialog('About Us', [
                  const Text(
                    'This app aims to help you manage your finances effectively and securely.',
                    style: TextStyle(fontSize: 14),
                  ),
                ]);
              },
            ),
            ListTile(
              leading: const Icon(Icons.feedback),
              title: const Text('Feedback'),
              onTap: _showFeedbackDialog,
            ),
          ],
        ),
      ),
    );
  }
}