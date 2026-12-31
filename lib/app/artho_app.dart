import 'package:flutter/material.dart';
import '../features/welcome/welcome_screen.dart';
import '../core/services/database_service.dart';
import 'theme.dart';

class ArthoApp extends StatefulWidget {
  const ArthoApp({super.key});

  @override
  State<ArthoApp> createState() => _ArthoAppState();
}

class _ArthoAppState extends State<ArthoApp> {
  @override
  void initState() {
    super.initState();
    DatabaseService.initUser();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ARTHO',
      debugShowCheckedModeBanner: false,
      theme: ArthoTheme.darkTheme,
      home: const WelcomeScreen(),
    );
  }
}