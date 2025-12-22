import 'package:flutter/material.dart';

/// Offline quiz screen where leader manages everything on one device
/// Leader reads questions aloud and records answers for all players
class OfflineQuizScreen extends StatefulWidget {
  final String quizTitle;
  final List<String> categories;

  const OfflineQuizScreen({
    super.key,
    required this.quizTitle,
    required this.categories,
  });

  @override
  State<OfflineQuizScreen> createState() => _OfflineQuizScreenState();
}

class _OfflineQuizScreenState extends State<OfflineQuizScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quizTitle),
      ),
      body: const Center(
        child: Text('Offline Quiz Screen - Coming Soon'),
      ),
    );
  }
}