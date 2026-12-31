import 'package:flutter/material.dart';
import '../features/welcome/welcome_screen.dart';
import 'theme.dart';

class ArthoApp extends StatelessWidget {
  const ArthoApp({super.key});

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