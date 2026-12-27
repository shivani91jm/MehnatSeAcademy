import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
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

  static const navy = Color(0xff092b70);
  static const blue = Color(0xff086fe8);
  static const slate = Color(0xff496481);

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
    final progress = (questionIndex + 1) / questions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _TestsIntro(),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth < 620
                ? constraints.maxWidth
                : (constraints.maxWidth - 16) / 2;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: cardWidth,
                  child: const _TestCard(
                    title: 'UPSC General Studies',
                    questions: 100,
                    minutes: 120,
                    icon: Icons.account_balance_rounded,
                    tag: 'POPULAR',
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: const _TestCard(
                    title: 'Quantitative Aptitude',
                    questions: 50,
                    minutes: 60,
                    icon: Icons.calculate_rounded,
                    tag: 'PRACTICE',
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 28),
        _QuizPanel(
          question: question,
          questionIndex: questionIndex,
          questionCount: questions.length,
          selected: selected,
          seconds: seconds,
          progress: progress,
          onSelect: (value) => setState(() => selected = value),
          onNext: _nextQuestion,
        ),
      ],
    );
  }

  void _nextQuestion() {
    if (selected < 0) return;

    if (questionIndex + 1 < questions.length) {
      setState(() {
        questionIndex++;
        selected = -1;
      });
      return;
    }

    timer?.cancel();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sample quiz completed')),
    );
  }
}

class _TestsIntro extends StatelessWidget {
  const _TestsIntro();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xff092b70), Color(0xff086fe8)],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xff086fe8).withOpacity(.20),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: const Icon(Icons.fact_check_rounded, color: Colors.white, size: 30),
        ),
        const SizedBox(height: 13),
        const Text(
          'Practice. Improve. Succeed.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xff092b70),
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Choose a practice set or try the sample quiz below to test your preparation.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xff496481), height: 1.5, fontSize: 13),
        ),
      ],
    );
  }
}

class _TestCard extends StatefulWidget {
  final String title;
  final int questions;
  final int minutes;
  final IconData icon;
  final String tag;

  const _TestCard({
    required this.title,
    required this.questions,
    required this.minutes,
    required this.icon,
    required this.tag,
  });

  @override
  State<_TestCard> createState() => _TestCardState();
}

class _TestCardState extends State<_TestCard> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.translationValues(0, hovered ? -4 : 0, 0),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(.94),
              const Color(0xfff0f7ff).withOpacity(.90),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: hovered ? const Color(0xff86c4ff) : const Color(0xffc5e3ff),
            width: 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xff086fe8).withOpacity(hovered ? .14 : .07),
              blurRadius: hovered ? 22 : 14,
              offset: Offset(0, hovered ? 10 : 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xff092b70), Color(0xff086fe8)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(widget.icon, color: Colors.white, size: 23),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xffe7f2ff),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    widget.tag,
                    style: const TextStyle(
                      color: Color(0xff086fe8),
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .8,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              widget.title,
              style: const TextStyle(
                color: Color(0xff092b70),
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.quiz_outlined, color: Color(0xff086fe8), size: 16),
                const SizedBox(width: 6),
                Text(
                  '${widget.questions} questions',
                  style: const TextStyle(color: Color(0xff496481), fontSize: 12),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.schedule_rounded, color: Color(0xff086fe8), size: 16),
                const SizedBox(width: 6),
                Text(
                  '${widget.minutes} min',
                  style: const TextStyle(color: Color(0xff496481), fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xff086fe8),
                  side: const BorderSide(color: Color(0xffc5e3ff)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                ),
                child: const Text('Coming soon'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizPanel extends StatelessWidget {
  final (String, List<String>, int) question;
  final int questionIndex;
  final int questionCount;
  final int selected;
  final int seconds;
  final double progress;
  final ValueChanged<int> onSelect;
  final VoidCallback onNext;

  const _QuizPanel({
    required this.question,
    required this.questionIndex,
    required this.questionCount,
    required this.selected,
    required this.seconds,
    required this.progress,
    required this.onSelect,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.82),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white, width: 1.4),
            boxShadow: [
              BoxShadow(
                color: const Color(0xff086fe8).withOpacity(.08),
                blurRadius: 22,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Sample practice quiz',
                      style: TextStyle(
                        color: Color(0xff092b70),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(
                      color: seconds <= 10
                          ? const Color(0xffffe9ed)
                          : const Color(0xffe7f2ff),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 16,
                          color: seconds <= 10
                              ? const Color(0xffc62845)
                              : const Color(0xff086fe8),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${seconds}s',
                          style: TextStyle(
                            color: seconds <= 10
                                ? const Color(0xffc62845)
                                : const Color(0xff092b70),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: const Color(0xffdcecff),
                  valueColor: const AlwaysStoppedAnimation(Color(0xff086fe8)),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'QUESTION ${questionIndex + 1} OF $questionCount',
                style: const TextStyle(
                  color: Color(0xff496481),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                question.$1,
                style: const TextStyle(
                  color: Color(0xff092b70),
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < question.$2.length; i++)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: selected == i
                        ? const Color(0xffe7f2ff)
                        : Colors.white.withOpacity(.72),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected == i
                          ? const Color(0xff086fe8)
                          : const Color(0xffdcecff),
                    ),
                  ),
                  child: RadioListTile<int>(
                    value: i,
                    groupValue: selected,
                    activeColor: const Color(0xff086fe8),
                    onChanged: (value) {
                      if (value != null) onSelect(value);
                    },
                    title: Text(
                      question.$2[i],
                      style: const TextStyle(
                        color: Color(0xff092b70),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: selected < 0 ? null : onNext,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(
                    questionIndex + 1 < questionCount
                        ? 'Next question'
                        : 'Finish quiz',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff086fe8),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xffcbdcf0),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
