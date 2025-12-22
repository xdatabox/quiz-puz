import 'package:flutter/material.dart';
import 'enhanced_quiz_screen.dart';

class TestScreen extends StatelessWidget {
  const TestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Test')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EnhancedQuizScreen(
                  quizTitle: 'Test Quiz',
                ),
              ),
            );
          },
          child: const Text('Start Quiz'),
        ),
      ),
    );
  }
}
