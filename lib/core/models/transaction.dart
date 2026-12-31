class Transaction {
  final String id;
  final String title;
  final String description;
  final String type; // 'income' or 'expense'
  final String category;
  final String unit;
  final double quantity;
  final double unitPrice;
  final double total;
  final String account;
  final DateTime date;
  final String source; // 'manual' or 'voice'

  Transaction({
    required this.id,
    required this.title,
    this.description = '',
    required this.type,
    required this.category,
    this.unit = '',
    this.quantity = 1,
    this.unitPrice = 0,
    required this.total,
    this.account = 'Cash',
    required this.date,
    this.source = 'manual',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'type': type,
        'category': category,
        'unit': unit,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'total': total,
        'account': account,
        'date': date.toIso8601String(),
        'yearMonth': '${date.year}-${date.month.toString().padLeft(2, '0')}',
        'source': source,
      };

  factory Transaction.fromMap(Map<String, dynamic> m) => Transaction(
        id: m['id'] ?? '',
        title: m['title'] ?? '',
        description: m['description'] ?? '',
        type: m['type'] ?? 'expense',
        category: m['category'] ?? 'Other',
        unit: m['unit'] ?? '',
        quantity: (m['quantity'] ?? 1).toDouble(),
        unitPrice: (m['unitPrice'] ?? 0).toDouble(),
        total: (m['total'] ?? 0).toDouble(),
        account: m['account'] ?? 'Cash',
        date: DateTime.parse(m['date']),
        source: m['source'] ?? 'manual',
      );
}