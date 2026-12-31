import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(double amount, {String currency = 'BDT'}) {
    final symbol = _symbol(currency);
    final f = NumberFormat('#,##0.00');
    return '$symbol${f.format(amount)}';
  }

  static String _symbol(String currency) {
    switch (currency) {
      case 'USD': return '\$';
      case 'EUR': return '€';
      case 'GBP': return '£';
      case 'INR': return '₹';
      case 'BDT':
      default: return '৳';
    }
  }
}