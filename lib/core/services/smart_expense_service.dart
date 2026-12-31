import '../models/transaction.dart';
import '../models/category_library.dart';

class UnnecessaryExpenseFinding {
  final Transaction transaction;
  final String reason;
  final double possibleSaving;

  UnnecessaryExpenseFinding({
    required this.transaction,
    required this.reason,
    required this.possibleSaving,
  });
}

class SmartExpenseService {
  /// Deterministic rules based only on actual user records.
  static List<UnnecessaryExpenseFinding> analyze(
      List<Transaction> all, double monthlyBudget) {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final thisMonth = all.where((t) =>
        t.type == 'expense' && !t.date.isBefore(monthStart)).toList();

    final findings = <UnnecessaryExpenseFinding>[];
    final seen = <String>{};

    // Rule 1: Discretionary category total > 25% of monthly expense
    final totalExpense = thisMonth.fold<double>(0, (s, t) => s + t.total);
    final categoryTotals = <String, double>{};
    for (final t in thisMonth) {
      categoryTotals[t.category] = (categoryTotals[t.category] ?? 0) + t.total;
    }

    for (final entry in categoryTotals.entries) {
      if (CategoryLibrary.discretionaryCategories.contains(entry.key) &&
          totalExpense > 0 &&
          entry.value / totalExpense > 0.25) {
        final topTx = thisMonth
            .where((t) => t.category == entry.key)
            .reduce((a, b) => a.total > b.total ? a : b);
        if (seen.add('cat_${entry.key}')) {
          findings.add(UnnecessaryExpenseFinding(
            transaction: topTx,
            reason:
                '${entry.key} is ${(entry.value / totalExpense * 100).toStringAsFixed(1)}% of this month\'s expenses (above 25% threshold).',
            possibleSaving: entry.value * 0.25,
          ));
        }
      }
    }

    // Rule 2: Duplicate transaction (same title, total, date within 1 day)
    final dupChecked = <String>{};
    for (final t in thisMonth) {
      final key = '${t.title}_${t.total.toStringAsFixed(0)}';
      if (seen.add('dup_$key')) {
        final matches = thisMonth
            .where((x) =>
                x.id != t.id &&
                x.title == t.title &&
                (x.total - t.total).abs() < 0.01 &&
                x.date.difference(t.date).inDays.abs() <= 1)
            .toList();
        if (matches.isNotEmpty && dupChecked.add(key)) {
          findings.add(UnnecessaryExpenseFinding(
            transaction: matches.first,
            reason: 'Possible duplicate transaction detected (same title and amount within 1 day).',
            possibleSaving: matches.first.total,
          ));
        }
      }
    }

    // Rule 3: Budget exceeded
    if (monthlyBudget > 0 && totalExpense > monthlyBudget) {
      final over = totalExpense - monthlyBudget;
      final top = thisMonth.reduce((a, b) => a.total > b.total ? a : b);
      findings.add(UnnecessaryExpenseFinding(
        transaction: top,
        reason: 'Monthly budget exceeded by ${over.toStringAsFixed(2)}.',
        possibleSaving: over,
      ));
    }

    // Rule 4: Frequent small discretionary spend (3+ same category in month)
    final freq = <String, List<Transaction>>{};
    for (final t in thisMonth) {
      if (CategoryLibrary.discretionaryCategories.contains(t.category)) {
        freq.putIfAbsent(t.category, () => []).add(t);
      }
    }
    for (final e in freq.entries) {
      if (e.value.length >= 3) {
        findings.add(UnnecessaryExpenseFinding(
          transaction: e.value.first,
          reason: '${e.key} purchased ${e.value.length} times this month.',
          possibleSaving: e.value.map((t) => t.total).reduce((a, b) => a + b) * 0.3,
        ));
      }
    }

    return findings;
  }
}