class Transaction {
  final String id;
  final String title;
  final String type; // 'income' or 'expense'
  final double amount;
  final DateTime date;

  Transaction({
    required this.id,
    required this.title,
    required this.type,
    required this.amount,
    required this.date,
  });
}