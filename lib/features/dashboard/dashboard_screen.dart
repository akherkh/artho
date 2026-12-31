import 'package:flutter/material.dart';
import '../../core/models/transaction.dart';
import '../../core/utils/currency_formatter.dart';
import '../transactions/add_transaction_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<Transaction> _transactions = [];

  double get totalIncome => _transactions
      .where((t) => t.type == 'income')
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => t.type == 'expense')
      .fold(0, (sum, t) => sum + t.amount);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ARTHO Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: const Color(0xFF112240),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('Total Income: ${CurrencyFormatter.format(totalIncome)}',
                        style: const TextStyle(color: Colors.greenAccent)),
                    Text('Total Expense: ${CurrencyFormatter.format(totalExpense)}',
                        style: const TextStyle(color: Colors.redAccent)),
                    Text(
                      'Balance: ${CurrencyFormatter.format(totalIncome - totalExpense)}',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _transactions.isEmpty
                  ? const Center(child: Text('No transactions yet.'))
                  : ListView.builder(
                      itemCount: _transactions.length,
                      itemBuilder: (_, i) {
                        final t = _transactions[i];
                        return ListTile(
                          title: Text(t.title),
                          subtitle: Text(t.type.toUpperCase()),
                          trailing: Text(
                            CurrencyFormatter.format(
                                t.type == 'income' ? t.amount : -t.amount),
                            style: TextStyle(
                                color: t.type == 'income'
                                    ? Colors.green
                                    : Colors.red),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push<Transaction>(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
          if (result != null) {
            setState(() => _transactions.add(result));
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}