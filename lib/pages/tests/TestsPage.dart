import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mehnatse_product/core/AppColors.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';

class TestsPage extends StatefulWidget {
  const TestsPage({super.key});

  @override
  State<TestsPage> createState() => _TestsPageState();
}

class _TestsPageState extends State<TestsPage> {
  final questions = const [
    ('What is 12 × 8?', ['96', '88', '108', '72'], 0),
    ('Which is a primary color?', ['Green', 'Purple', 'Blue', 'Orange'], 2),
  ];
  int questionIndex = 0;
  int selected = -1;
  int seconds = 60;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (seconds == 0) {
        timer?.cancel();
      } else {
        setState(() => seconds--);
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[questionIndex];
    return CoursePageShell(
      title: 'Mock Tests & Practice Quizzes',
      content: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Assessments',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: const [
              _TestCard(
                title: 'UPSC General Studies',
                questions: 100,
                minutes: 120,
              ),
              _TestCard(
                title: 'Quantitative Aptitude',
                questions: 50,
                minutes: 60,
              ),
            ],
          ),
          const SizedBox(height: 28),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sample quiz • ${questionIndex + 1}/${questions.length}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Chip(
                        avatar: const Icon(Icons.timer, size: 18),
                        label: Text('${seconds}s'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    question.$1,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < question.$2.length; i++)
                    RadioListTile<int>(
                      value: i,
                      groupValue: selected,
                      onChanged: (value) =>
                          setState(() => selected = value ?? -1),
                      title: Text(question.$2[i]),
                    ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: selected < 0
                        ? null
                        : () {
                            if (questionIndex + 1 < questions.length) {
                              setState(() {
                                questionIndex++;
                                selected = -1;
                              });
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Sample quiz completed'),
                                ),
                              );
                            }
                          },
                    child: Text(
                      questionIndex + 1 < questions.length
                          ? 'Next question'
                          : 'Finish quiz',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TestCard extends StatelessWidget {
  final String title;
  final int questions;
  final int minutes;

  const _TestCard({
    required this.title,
    required this.questions,
    required this.minutes,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text('$questions questions • $minutes minutes'),
              const SizedBox(height: 12),
              const FilledButton(onPressed: null, child: Text('Start test')),
            ],
          ),
        ),
      ),
    );
  }
}
