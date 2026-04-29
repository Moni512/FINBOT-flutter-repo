import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _emailController;
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _typeController;
  late TextEditingController _incomeController;

  @override
  void initState() {
    super.initState();
    final appState = context.read<AppState>();
    _emailController = TextEditingController(text: appState.userEmail);
    _nameController = TextEditingController(text: appState.userName);
    _ageController = TextEditingController(text: appState.userAge);
    _typeController = TextEditingController(text: appState.employmentType);
    _incomeController = TextEditingController(text: appState.userIncome.toString());
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _typeController.dispose();
    _incomeController.dispose();
    super.dispose();
  }

  void _showEditProfileDialog() {
    final appState = context.read<AppState>();
    final nameCtrl = TextEditingController(text: appState.userName);
    final ageCtrl = TextEditingController(text: appState.userAge);
    final typeCtrl = TextEditingController(text: appState.employmentType);
    final incomeCtrl = TextEditingController(text: appState.userIncome.toString());
    final emailCtrl = TextEditingController(text: appState.userEmail);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ageCtrl,
                decoration: const InputDecoration(labelText: 'Age'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: typeCtrl,
                decoration: const InputDecoration(labelText: 'Work/Employment'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: incomeCtrl,
                decoration: const InputDecoration(labelText: 'Income'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.setUserName(nameCtrl.text.trim());
              appState.setUserEmail(emailCtrl.text.trim());
              appState.setUserAge(ageCtrl.text.trim());
              appState.setEmploymentType(typeCtrl.text.trim());
              appState.setUserIncome(
                double.tryParse(incomeCtrl.text.trim()) ?? appState.userIncome,
              );
              setState(() {
                _nameController.text = nameCtrl.text.trim();
                _emailController.text = emailCtrl.text.trim();
                _ageController.text = ageCtrl.text.trim();
                _typeController.text = typeCtrl.text.trim();
                _incomeController.text = incomeCtrl.text.trim();
              });
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Old Password'),
            ),
            TextField(
              controller: newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New Password'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () {
                if (oldPasswordController.text == 'password123') {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Password updated successfully!')));
                  Navigator.of(context).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Incorrect old password.'),
                      backgroundColor: Colors.red));
                }
              },
              child: const Text('Confirm')),
        ],
      ),
    );
  }

  void _showLogoutConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('No')),
          ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
              },
              child: const Text('Yes')),
        ],
      ),
    );
  }

  Widget _buildProfileRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.blueAccent,
                  child: Text(
                    appState.userName.isNotEmpty ? appState.userName[0] : 'U',
                    style: const TextStyle(fontSize: 36, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(appState.userName.isNotEmpty ? appState.userName : 'User',
                        style: Theme.of(context).textTheme.headlineSmall),
                    TextButton(
                      onPressed: _showEditProfileDialog,
                      child: const Text('Edit Profile',
                          style: TextStyle(decoration: TextDecoration.underline)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            _buildProfileRow('Email',
                appState.userEmail.isNotEmpty ? appState.userEmail : 'Not set'),
            _buildProfileRow(
                'Age', appState.userAge.isNotEmpty ? appState.userAge : 'Not set'),
            _buildProfileRow('Work',
                appState.employmentType.isNotEmpty ? appState.employmentType : 'Not set'),
            _buildProfileRow(
                'Income', '₹${appState.userIncome.toStringAsFixed(2)}'),
            const SizedBox(height: 30),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('Change Password'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showChangePasswordDialog,
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showLogoutConfirmationDialog,
            ),
          ],
        ),
      ),
    );
  }
}