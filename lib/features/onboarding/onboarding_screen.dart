import 'package:flutter/material.dart';
import '../../core/models/app_settings.dart';
import '../../core/models/category_library.dart';
import '../../core/services/database_service.dart';
import '../dashboard/dashboard_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  final AppSettings _settings = AppSettings();
  final _balanceCtrl = TextEditingController(text: '0');
  final _budgetCtrl = TextEditingController(text: '0');
  final _savingsCtrl = TextEditingController(text: '0');
  String _currency = 'BDT';
  String _language = 'en';
  String _account = 'Cash';
  String _fixedIncomeSource = 'Salary';
  String _fixedExpenseSource = 'House Rent';

  Future<void> _finish() async {
    _settings.currency = _currency;
    _settings.language = _language;
    _settings.openingBalance = double.tryParse(_balanceCtrl.text) ?? 0;
    _settings.defaultAccount = _account;
    _settings.monthlyBudget = double.tryParse(_budgetCtrl.text) ?? 0;
    _settings.savingsTarget = double.tryParse(_savingsCtrl.text) ?? 0;
    await DatabaseService.saveSettings(_settings);
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Currency & Language',
      'Opening Balance & Account',
      'Fixed Income Sources',
      'Fixed Expense Sources',
      'Monthly Budget & Savings Goal',
    ];
    return Scaffold(
      appBar: AppBar(title: Text('Setup ${_step + 1}/5 · ${titles[_step]}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _buildStep()),
            Row(
              children: [
                if (_step > 0)
                  OutlinedButton(
                    onPressed: () => setState(() => _step--),
                    child: const Text('Back'),
                  ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    if (_step < 4) {
                      setState(() => _step++);
                    } else {
                      _finish();
                    }
                  },
                  child: Text(_step < 4 ? 'Next' : 'Finish Setup'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return Column(
          children: [
            DropdownButtonFormField<String>(
              value: _currency,
              decoration: const InputDecoration(labelText: 'Currency'),
              items: ['BDT', 'USD', 'EUR', 'GBP', 'INR']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _currency = v!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _language,
              decoration: const InputDecoration(labelText: 'Language'),
              items: const [
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'bn', child: Text('বাংলা')),
              ],
              onChanged: (v) => setState(() => _language = v!),
            ),
          ],
        );
      case 1:
        return Column(
          children: [
            TextField(
              controller: _balanceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Opening Balance'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _account,
              decoration: const InputDecoration(labelText: 'Default Account'),
              items: CategoryLibrary.accounts
                  .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                  .toList(),
              onChanged: (v) => setState(() => _account = v!),
            ),
          ],
        );
      case 2:
        return Column(
          children: [
            const Text('Select your main fixed income source:'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _fixedIncomeSource,
              isExpanded: true,
              items: CategoryLibrary.incomeCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _fixedIncomeSource = v!),
            ),
          ],
        );
      case 3:
        return Column(
          children: [
            const Text('Select your main fixed expense source:'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _fixedExpenseSource,
              isExpanded: true,
              items: CategoryLibrary.expenseCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _fixedExpenseSource = v!),
            ),
          ],
        );
      case 4:
      default:
        return Column(
          children: [
            TextField(
              controller: _budgetCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Monthly Spending Budget'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _savingsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Monthly Savings Target'),
            ),
          ],
        );
    }
  }
}