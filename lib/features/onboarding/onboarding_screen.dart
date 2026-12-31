import 'package:flutter/material.dart';
import '../dashboard/dashboard_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Select Currency: ৳ BDT',
                style: TextStyle(fontSize: 18)),
            const Text('Language: English / বাংলা'),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const DashboardScreen()));
              },
              child: const Text('Finish Setup'),
            ),
          ],
        ),
      ),
    );
  }
}