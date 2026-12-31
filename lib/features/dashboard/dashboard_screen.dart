import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/models/transaction.dart';
import '../../core/models/app_settings.dart';
import '../../core/services/database_service.dart';
import '../../core/services/smart_expense_service.dart';
import '../../core/utils/currency_formatter.dart';
import '../transactions/add_transaction_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Transaction> _all = [];
  AppSettings _settings = AppSettings();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final uid = await DatabaseService.initUser();
    final settings = await DatabaseService.loadSettings();
    final tx = await DatabaseService.getTransactions();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _all = tx;
      _loading = false;
    });
  }

  double _sum(List<Transaction> list, String type) =>
      list.where((t) => t.type == type).fold(0.0, (s, t) => s + t.total);

  String _fmt(double v) => CurrencyFormatter.format(v, currency: _settings.currency);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monthStart = DateTime(now.year, now.month, 1);
    final prevMonthStart = DateTime(now.year, now.month - 1, 1);
    final prevMonthEnd = monthStart.subtract(const Duration(days: 1));

    final todayTx = _all.where((t) => !t.date.isBefore(today)).toList();
    final thisMonthTx = _all.where((t) => !t.date.isBefore(monthStart)).toList();
    final prevMonthTx = _all
        .where((t) =>
            !t.date.isBefore(prevMonthStart) &&
            !t.date.isAfter(prevMonthEnd))
        .toList();

    final todayIncome = _sum(todayTx, 'income');
    final todayExpense = _sum(todayTx, 'expense');
    final monthIncome = _sum(thisMonthTx, 'income');
    final monthExpense = _sum(thisMonthTx, 'expense');
    final prevIncome = _sum(prevMonthTx, 'income');
    final prevExpense = _sum(prevMonthTx, 'expense');
    final prevSaving = prevIncome - prevExpense;

    final findings =
        SmartExpenseService.analyze(_all, _settings.monthlyBudget);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ARTHO Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _summaryCard('Today Income / Expense',
                      '${_fmt(todayIncome)} / ${_fmt(todayExpense)}'),
                  _summaryCard('This Month Income / Expense',
                      '${_fmt(monthIncome)} / ${_fmt(monthExpense)}'),
                  _summaryCard('Previous Month Income / Expense',
                      '${_fmt(prevIncome)} / ${_fmt(prevExpense)}'),
                  _summaryCard('Previous Month Saving', _fmt(prevSaving)),
                  _summaryCard(
                      'Smart Spending Review',
                      findings.isEmpty
                          ? 'No unnecessary expense detected.'
                          : '${findings.length} potential saving opportunity(ies)'),
                  if (findings.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Unnecessary Expense Findings',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber)),
                            const SizedBox(height: 8),
                            ...findings.take(5).map((f) => ListTile(
                                  dense: true,
                                  title: Text(f.transaction.title),
                                  subtitle: Text(f.reason),
                                  trailing: Text(
                                      _fmt(f.possibleSaving),
                                      style: const TextStyle(
                                          color: Colors.redAccent)),
                                )),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  const Text('6-Month Cash Flow Trend',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SizedBox(height: 200, child: _buildChart(now)),
                  const SizedBox(height: 16),
                  const Text('Recent Transactions',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (_all.isEmpty)
                    const Text('No transactions yet. Tap + to add one.')
                  else
                    ..._all.take(10).map((t) => ListTile(
                          title: Text(t.title),
                          subtitle: Text(
                              '${t.category} · ${t.date.toString().substring(0, 16)}'),
                          trailing: Text(
                            _fmt(t.type == 'income' ? t.total : -t.total),
                            style: TextStyle(
                                color: t.type == 'income'
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                                fontWeight: FontWeight.bold),
                          ),
                        )),
                ],
              ),
            ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'chart',
            onPressed: () {},
            child: const Icon(Icons.bar_chart),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'add',
            onPressed: () async {
              await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AddTransactionScreen()));
              _load();
            },
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(String title, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70)),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(DateTime now) {
    final months = <DateTime>[];
    for (int i = 5; i >= 0; i--) {
      months.add(DateTime(now.year, now.month - i, 1));
    }
    final incomeBars = <BarChartGroupData>[];
    final expenseBars = <BarChartGroupData>[];
    for (int i = 0; i < months.length; i++) {
      final m = months[i];
      final next = DateTime(m.year, m.month + 1, 1);
      final txs = _all.where((t) =>
          !t.date.isBefore(m) && t.date.isBefore(next));
      final inc = txs.where((t) => t.type == 'income').fold(0.0, (s, t) => s + t.total);
      final exp = txs.where((t) => t.type == 'expense').fold(0.0, (s, t) => s + t.total);
      incomeBars.add(BarChartGroupData(x: i, barRods: [
        BarChartRodData(toY: inc, color: Colors.greenAccent, width: 8),
      ]));
      expenseBars.add(BarChartGroupData(x: i, barRods: [
        BarChartRodData(toY: exp, color: Colors.redAccent, width: 8),
      ]));
    }

    return BarChart(
      BarChartData(
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= months.length) return const SizedBox();
                final m = months[idx];
                return Text('${m.month}', style: const TextStyle(fontSize: 10));
              },
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        barGroups: [
          ...incomeBars,
          // combine expense as second rod visually
        ],
      ),
    );
  }
}