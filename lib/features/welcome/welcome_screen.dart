import 'package:flutter/material.dart';
import '../onboarding/onboarding_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _lit = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        color: _lit ? const Color(0xFF0A192F) : Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lightbulb_outline,
                  size: 80,
                  color: _lit ? Colors.amber : Colors.white24),
              const SizedBox(height: 20),
              if (!_lit) ...[
                const Text('Pull the cord to illuminate',
                    style: TextStyle(color: Colors.white54)),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => setState(() => _lit = true),
                  child: const Text('Pull Cord'),
                ),
              ] else ...[
                const Text('ARTHO',
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                const Text('Your Money. Your Direction.',
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const OnboardingScreen()));
                  },
                  child: const Text('Get Started'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}