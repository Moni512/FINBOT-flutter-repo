import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';

class RequirementScreen extends StatefulWidget {
  final String name;

  const RequirementScreen({super.key, required this.name});

  @override
  State<RequirementScreen> createState() => _RequirementScreenState();
}

class _RequirementScreenState extends State<RequirementScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _incomeController = TextEditingController();
  final TextEditingController _savingsGoalController = TextEditingController();

  String? _gender;
  String? _employmentType;
  String? _maritalStatus;
  String? _salaryType;

  void _onSavePressed() {
    if (_formKey.currentState!.validate() &&
        _gender != null &&
        _employmentType != null &&
        _maritalStatus != null &&
        _salaryType != null) {
      // Update AppState with collected info before navigating
      final appState = Provider.of<AppState>(context, listen: false);
      appState.setUserName(widget.name);
      appState.setUserAge(_ageController.text);
      appState.setEmploymentType(_employmentType!);
      appState.setUserIncome(double.tryParse(_incomeController.text) ?? 0.0);
      // Savings goal is optional
      if (_savingsGoalController.text.isNotEmpty) {
        final savingsGoal = double.tryParse(_savingsGoalController.text) ?? 0.0;
        appState.update(
          savingsGoal: savingsGoal,
        );
      }

      // Navigate to Expense Allocation screen
      Navigator.pushReplacementNamed(context, '/expense-allocation');
    } else {
      // Show error if any mandatory fields missing
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please fill all mandatory fields.'),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  void dispose() {
    _ageController.dispose();
    _incomeController.dispose();
    _savingsGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, ${widget.name}!'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Please provide some more details to get started.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 30),
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Age *',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10.0))),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Age is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text('Gender *', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8.0,
                children: ['Male', 'Female', 'Not Specified'].map((gender) {
                  return ChoiceChip(
                    label: Text(gender),
                    selected: _gender == gender,
                    onSelected: (selected) {
                      setState(() {
                        _gender = selected ? gender : null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text('Employment Type *', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8.0,
                children: ['Working Professional', 'Student', 'Home maker']
                    .map((type) => ChoiceChip(
                          label: Text(type),
                          selected: _employmentType == type,
                          onSelected: (selected) {
                            setState(() {
                              _employmentType = selected ? type : null;
                            });
                          },
                        ))
                    .toList(),
              ),
              const SizedBox(height: 20),
              const Text('Marital Status *', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8.0,
                children: ['Bachelor', 'Married'].map((status) {
                  return ChoiceChip(
                    label: Text(status),
                    selected: _maritalStatus == status,
                    onSelected: (selected) {
                      setState(() {
                        _maritalStatus = selected ? status : null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text('Salary Type *', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8.0,
                children: ['Daily wages', 'Monthly Income', 'Yearly Income'].map((salary) {
                  return ChoiceChip(
                    label: Text(salary),
                    selected: _salaryType == salary,
                    onSelected: (selected) {
                      setState(() {
                        _salaryType = selected ? salary : null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _incomeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Income *',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10.0))),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Income is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _savingsGoalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Savings Goal (optional)',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10.0))),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onSavePressed,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0)),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Save & Continue', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}