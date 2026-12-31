import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../core/models/transaction.dart';
import '../../core/models/category_library.dart';
import '../../core/services/database_service.dart';
import '../../core/services/voice_parser_service.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _qty = TextEditingController(text: '1');
  final _price = TextEditingController();
  final _total = TextEditingController();
  String _type = 'expense';
  String _category = 'Miscellaneous';
  String _unit = 'pcs';
  String _account = 'Cash';
  bool _saving = false;

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _listening = false;
  String _voiceText = '';

  double get _calculatedTotal {
    final q = double.tryParse(_qty.text) ?? 1;
    final p = double.tryParse(_price.text) ?? 0;
    if (p > 0) return q * p;
    return double.tryParse(_total.text) ?? 0;
  }

  @override
  void initState() {
    super.initState();
    _qty.addListener(() => setState(() {}));
    _price.addListener(() => setState(() {}));
    _total.addListener(() => setState(() {}));
  }

  Future<void> _startVoice() async {
    final available = await _speech.initialize(
      onStatus: (s) {
        if (s == 'done' || s == 'notListening') {
          setState(() => _listening = false);
          _processVoice();
        }
      },
      onError: (e) {
        setState(() => _listening = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Voice error: $e')));
      },
    );
    if (!available) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Speech recognition not available on device')));
      return;
    }
    setState(() => _listening = true);
    _speech.listen(
      onResult: (r) {
        setState(() => _voiceText = r.recognizedWords);
      },
      listenFor: const Duration(seconds: 8),
      localeId: 'en_US',
    );
  }

  Future<void> _processVoice() async {
    if (_voiceText.trim().isEmpty) return;
    final parsed = VoiceParserService.parse(_voiceText);
    if (parsed.transactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(parsed.warnings.join('\n'))));
      return;
    }
    // Take the first parsed transaction and fill the form; show all in snackbar
    final first = parsed.transactions.first;
    setState(() {
      _title.text = first.title;
      _desc.text = first.description;
      _qty.text = first.quantity.toString();
      _unit = first.unit;
      _price.text = first.unitPrice.toStringAsFixed(2);
      _total.text = first.total.toStringAsFixed(2);
      _type = first.type;
      _category = first.category;
    });
    if (parsed.transactions.length > 1) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'Detected ${parsed.transactions.length} transactions. First loaded in form. Add others manually or save one by one.')));
    }
    if (parsed.warnings.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(parsed.warnings.join(' · ')),
          backgroundColor: Colors.orange));
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final title = _title.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Title is required')));
      return;
    }
    final q = double.tryParse(_qty.text) ?? 1;
    final p = double.tryParse(_price.text) ?? 0;
    final total = p > 0 ? q * p : (double.tryParse(_total.text) ?? 0);
    if (total <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }
    setState(() => _saving = true);
    final tx = Transaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: _desc.text.trim(),
      type: _type,
      category: _category,
      unit: _unit,
      quantity: q,
      unitPrice: p > 0 ? p : total / q,
      total: total,
      account: _account,
      date: DateTime.now(),
    );
    await DatabaseService.addTransaction(tx);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Transaction')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'expense', label: Text('Expense')),
              ButtonSegment(value: 'income', label: Text('Income')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() {
              _type = s.first;
              _category = _type == 'income' ? 'Other Income' : 'Miscellaneous';
            }),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Title *'),
          ),
          TextField(
            controller: _desc,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _qty,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Qty'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _unit,
                  decoration: const InputDecoration(labelText: 'Unit'),
                  items: ['kg', 'pcs', 'litre', 'hour', 'trip', 'km']
                      .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                      .toList(),
                  onChanged: (v) => setState(() => _unit = v!),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Unit Price'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _total,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Total (or auto)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Auto Total: ${_calculatedTotal.toStringAsFixed(2)}',
              style: const TextStyle(
                  color: Colors.amber, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _category,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Category'),
            items: (_type == 'income'
                    ? CategoryLibrary.incomeCategories
                    : CategoryLibrary.expenseCategories)
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _category = v!),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _account,
            decoration: const InputDecoration(labelText: 'Account'),
            items: CategoryLibrary.accounts
                .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                .toList(),
            onChanged: (v) => setState(() => _account = v!),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('Voice Input',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const Spacer(),
                      IconButton(
                        icon: Icon(_listening ? Icons.stop : Icons.mic,
                            color: _listening ? Colors.red : Colors.amber),
                        onPressed: _listening ? () => _speech.stop() : _startVoice,
                      ),
                    ],
                  ),
                  Text(_voiceText.isEmpty ? 'Tap mic and speak...' : _voiceText,
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Save Transaction'),
          ),
        ],
      ),
    );
  }
}