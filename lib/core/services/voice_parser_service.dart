import '../models/category_library.dart';
import '../models/transaction.dart';

class ParsedVoiceResult {
  final String rawText;
  final String englishText;
  final List<Transaction> transactions;
  final List<String> warnings;

  ParsedVoiceResult({
    required this.rawText,
    required this.englishText,
    required this.transactions,
    required this.warnings,
  });
}

class VoiceParserService {
  /// Parses free-form speech (English or Bangla transliteration/script)
  /// into one or more Transaction drafts.
  static ParsedVoiceResult parse(String rawText) {
    final text = rawText.trim();
    final english = _normalizeToEnglish(text);
    final warnings = <String>[];
    final transactions = <Transaction>[];

    // Split by comma, semicolon, "and", "এবং", or Bangla danda
    final segments = english
        .split(RegExp(r'[,;।]|\band\b|এবং'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final now = DateTime.now();

    for (var seg in segments) {
      final tx = _parseSegment(seg, now, warnings);
      if (tx != null) transactions.add(tx);
    }

    if (transactions.isEmpty) {
      warnings.add('No transaction could be extracted. Please verify or type manually.');
    }

    return ParsedVoiceResult(
      rawText: text,
      englishText: english,
      transactions: transactions,
      warnings: warnings,
    );
  }

  static String _normalizeToEnglish(String input) {
    // Basic Bangla digit & common word normalization
    var s = input;
    s = s.replaceAll('০', '0').replaceAll('১', '1').replaceAll('২', '2')
        .replaceAll('৩', '3').replaceAll('৪', '4').replaceAll('৫', '5')
        .replaceAll('৬', '6').replaceAll('৭', '7').replaceAll('৮', '8')
        .replaceAll('৯', '9');
    s = s.replaceAll('টাকা', 'taka').replaceAll('কেজি', 'kg')
        .replaceAll('পিস', 'pcs').replaceAll('লিটার', 'litre')
        .replaceAll('আলু', 'potato').replaceAll('ভাড়া', 'fare')
        .replaceAll('গাড়ি', 'bus').replaceAll('রিকশা', 'rickshaw');
    return s;
  }

  static Transaction? _parseSegment(
      String segment, DateTime now, List<String> warnings) {
    final lower = segment.toLowerCase();

    // Extract amount: number followed by tk/taka/৳/taka/$
    final amountMatch = RegExp(
            r'(\d+(?:\.\d+)?)\s*(?:tk|taka|৳|rs|rupees?|dollars?|\$)')
        .firstMatch(lower);
    double? total;
    if (amountMatch != null) {
      total = double.tryParse(amountMatch.group(1)!);
    } else {
      final plainNum = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(lower);
      if (plainNum != null) total = double.tryParse(plainNum.group(1)!);
    }

    if (total == null) {
      warnings.add('No amount found in: "$segment"');
      return null;
    }

    // Extract qty + unit (e.g. "1 kg", "2 pcs", "3 litre")
    double qty = 1;
    String unit = 'pcs';
    final qtyUnit = RegExp(
            r'(\d+(?:\.\d+)?)\s*(kg|pcs|piece|pieces|litre|liter|l|hour|hr|trip|km)')
        .firstMatch(lower);
    if (qtyUnit != null) {
      qty = double.tryParse(qtyUnit.group(1)!) ?? 1;
      unit = qtyUnit.group(2)!;
    }

    // Infer income vs expense
    final incomeKeywords = ['salary', 'income', 'received', 'sold', 'profit', 'bonus', 'wage', 'got'];
    final isIncome = incomeKeywords.any((k) => lower.contains(k));

    // Infer category
    String category = isIncome ? 'Other Income' : 'Miscellaneous';
    for (final c in CategoryLibrary.expenseCategories) {
      if (lower.contains(c.toLowerCase())) {
        category = c;
        break;
      }
    }
    if (lower.contains('transport') || lower.contains('fare') || lower.contains('bus') ||
        lower.contains('rickshaw') || lower.contains('car') || lower.contains('garivara') ||
        lower.contains('kakril') || lower.contains('rampura')) {
      category = 'Bus';
    }
    if (lower.contains('potato') || lower.contains('alu') || lower.contains('veg')) {
      category = 'Groceries';
    }

    // Title extraction: remove amount/quantity tokens
    var title = segment
        .replaceAll(RegExp(r'\d+(?:\.\d+)?\s*(?:tk|taka|৳|rs|rupees?|dollars?)', caseSensitive: false), '')
        .replaceAll(RegExp(r'\d+(?:\.\d+)?\s*(?:kg|pcs|litre|hour|trip|km)', caseSensitive: false), '')
        .replaceAll(RegExp(r'\b(to|from|asa|jawa)\b', caseSensitive: false), '')
        .trim();
    title = title.replaceAll(RegExp(r'\s+'), ' ');
    if (title.isEmpty) title = category;

    final unitPrice = qty > 0 ? total / qty : total;
    final calculated = qty * unitPrice;
    if ((calculated - total).abs() > 0.01) {
      warnings.add('Quantity × Unit Price mismatch in "$segment".');
    }

    return Transaction(
      id: 'voice_${DateTime.now().millisecondsSinceEpoch}_${segment.hashCode}',
      title: title,
      description: segment,
      type: isIncome ? 'income' : 'expense',
      category: category,
      unit: unit,
      quantity: qty,
      unitPrice: unitPrice,
      total: total,
      account: 'Cash',
      date: now,
      source: 'voice',
    );
  }
}