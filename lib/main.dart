import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app/artho_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init skipped: $e');
  }
  runApp(const ArthoApp());
}