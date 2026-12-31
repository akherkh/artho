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
      body: GestureDetector(
        onVerticalDragUpdate: (details) {
          if (details.delta.dy > 2) setState(() => _lit = true);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 700),
          color: _lit ? const Color(0xFF0A192F) : Colors.black,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 700),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: _lit
                        ? [
                            BoxShadow(
                              color: Colors.amber.withOpacity(0.6),
                              blurRadius: 80,
                              spreadRadius: 40,
                            ),
                          ]
                        : [],
                  ),
                  child: Icon(
                    Icons.lightbulb_outline,
                    size: 96,
                    color: _lit ? Colors.amber : Colors.white24,
                  ),
                ),
                const SizedBox(height: 24),
                if (!_lit) ...[
                  const Text('Pull down to illuminate',
                      style: TextStyle(color: Colors.white54)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => setState(() => _lit = true),
                    child: const Text('Pull Cord'),
                  ),
                ] else ...[
                  const Text('ARTHO',
                      style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          color: Colors.white)),
                  const Text('Your Money. Your Direction.',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 40),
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
      ),
    );
  }
}