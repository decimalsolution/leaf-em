import 'package:flutter/material.dart';

class QuizDetails extends StatefulWidget {
  const QuizDetails({super.key});

  @override
  State<QuizDetails> createState() => _QuizDetailsState();
}

class _QuizDetailsState extends State<QuizDetails> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Details'),
        backgroundColor: Colors.green,
      ),
      body: Center(
        child: Text(
          'Quiz Details will be displayed here.',
          style: TextStyle(fontSize: 20, color: Colors.black),
        ),
      ),
    );
  }
}
