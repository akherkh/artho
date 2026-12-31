import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';
import '../models/app_settings.dart';

class DatabaseService {
  static final _firestore = FirebaseFirestore.instance;
  static String? _uid;
  static bool firebaseReady = false;

  static Future<String?> initUser() async {
    try {
      final auth = FirebaseAuth.instance;
      UserCredential cred;
      if (auth.currentUser == null) {
        cred = await auth.signInAnonymously();
      } else {
        cred = await auth.signInWithCredential(auth.currentUser!.credential!);
      }
      _uid = cred.user!.uid;
      firebaseReady = true;
      await _ensureUserDoc();
      return _uid;
    } catch (e) {
      // Fallback local UID
      final prefs = await SharedPreferences.getInstance();
      _uid = prefs.getString('local_uid') ?? 'local_${DateTime.now().millisecondsSinceEpoch}';
      await prefs.setString('local_uid', _uid!);
      firebaseReady = false;
      return _uid;
    }
  }

  static Future<void> _ensureUserDoc() async {
    if (!firebaseReady || _uid == null) return;
    final ref = _firestore.collection('users').doc(_uid);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({'createdAt': DateTime.now().toIso8601String()});
    }
  }

  static String get uid => _uid ?? '';

  static Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('settings', _encode(settings));
    if (firebaseReady) {
      await _firestore
          .collection('users')
          .doc(_uid)
          .collection('profile')
          .doc('preferences')
          .set(settings.toMap());
    }
  }

  static Future<AppSettings> loadSettings() async {
    if (firebaseReady) {
      final doc = await _firestore
          .collection('users')
          .doc(_uid)
          .collection('profile')
          .doc('preferences')
          .get();
      if (doc.exists) return AppSettings.fromMap(doc.data()!);
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('settings');
    if (raw == null) return AppSettings();
    return _decodeSettings(raw);
  }

  static String _encode(AppSettings s) =>
      s.toMap().entries.map((e) => '${e.key}=${e.value}').join('|');

  static AppSettings _decodeSettings(String raw) {
    final map = <String, dynamic>{};
    for (final pair in raw.split('|')) {
      final idx = pair.indexOf('=');
      if (idx > 0) map[pair.substring(0, idx)] = pair.substring(idx + 1);
    }
    return AppSettings.fromMap(map);
  }

  static Future<void> addTransaction(Transaction tx) async {
    if (firebaseReady) {
      await _firestore
          .collection('users')
          .doc(_uid)
          .collection('transactions')
          .doc(tx.id)
          .set(tx.toMap());
    }
    // Always mirror locally
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('tx_local') ?? [];
    list.add(tx.id);
    await prefs.setStringList('tx_local', list);
  }

  static Future<List<Transaction>> getTransactions() async {
    if (firebaseReady) {
      final snap = await _firestore
          .collection('users')
          .doc(_uid)
          .collection('transactions')
          .orderBy('date', descending: true)
          .get();
      return snap.docs.map((d) => Transaction.fromMap(d.data())).toList();
    }
    return [];
  }

  static Future<void> deleteTransaction(String id) async {
    if (firebaseReady) {
      await _firestore
          .collection('users')
          .doc(_uid)
          .collection('transactions')
          .doc(id)
          .delete();
    }
  }
}