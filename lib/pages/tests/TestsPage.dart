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

    return CoursePageShell(
      title: 'Mock Tests & Practice Quizzes',
      glassContent: false,
      showHero: false,
      content: LayoutBuilder(
        builder: (context, constraints) {
          final mobile = constraints.maxWidth < 650;
          final columns = constraints.maxWidth < 760 ? 1 : 2;
          final cardWidth = columns == 1
              ? constraints.maxWidth
              : (constraints.maxWidth - 18) / 2;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TestsIntro(mobile: mobile),
              const SizedBox(height: 26),
              _SectionHeading(
                eyebrow: 'CHOOSE YOUR PRACTICE',
                title: 'Prepare with a purpose',
                subtitle: 'Focused practice sets to strengthen concepts and exam confidence.',
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 18,
                runSpacing: 18,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: const _TestCard(
                      title: 'UPSC General Studies',
                      description: 'Build a strong foundation across key general studies topics.',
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
                      description: 'Improve speed, accuracy and problem-solving skills.',
                      questions: 50,
                      minutes: 60,
                      icon: Icons.calculate_rounded,
                      tag: 'PRACTICE',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              _SectionHeading(
                eyebrow: 'YOUR PREPARATION TOOLKIT',
                title: 'A smarter way to prepare',
                subtitle: 'Practice consistently, understand your progress and build exam-day confidence.',
              ),
              const SizedBox(height: 16),
              const Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  _PrepInfoCard(icon: Icons.menu_book_rounded, title: 'Concept clarity', detail: 'Strengthen fundamentals with focused question sets.'),
                  _PrepInfoCard(icon: Icons.speed_rounded, title: 'Time management', detail: 'Build accuracy while practising against the clock.'),
                  _PrepInfoCard(icon: Icons.analytics_rounded, title: 'Review & improve', detail: 'Learn from every attempt and revisit weak topics.'),
                ],
              ),
              const SizedBox(height: 34),
              _SectionHeading(
                eyebrow: 'TRY IT NOW',
                title: 'Sample practice quiz',
                subtitle: 'Experience the question flow before starting a full-length test.',
              ),
              const SizedBox(height: 16),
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
        },
      ),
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
  final bool mobile;
  const _TestsIntro({required this.mobile});

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.88),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xffc5e3ff)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome_rounded, color: Color(0xff086fe8), size: 15),
              SizedBox(width: 7),
              Text(
                'LEARN • PRACTICE • ACHIEVE',
                style: TextStyle(
                  color: Color(0xff086fe8),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Practice today.\nPerform better tomorrow.',
          style: TextStyle(
            color: const Color(0xff092b70),
            fontSize: mobile ? 31 : 43,
            height: 1.08,
            fontWeight: FontWeight.w900,
            letterSpacing: -.8,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Turn preparation into progress with structured mock tests, focused practice and instant feedback.',
          style: TextStyle(color: Color(0xff496481), fontSize: 15, height: 1.6),
        ),
        const SizedBox(height: 18),
        const Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _MiniFeature(icon: Icons.track_changes_rounded, label: 'Focused practice'),
            _MiniFeature(icon: Icons.timer_outlined, label: 'Timed quizzes'),
            _MiniFeature(icon: Icons.insights_rounded, label: 'Build confidence'),
          ],
        ),
      ],
    );

    final visual = Container(
      height: mobile ? 150 : 220,
      width: mobile ? double.infinity : 250,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff0c83f5), Color(0xff092b70)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff086fe8).withOpacity(.22),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(top: -28, right: -18, child: _GlowCircle(size: 120)),
          Positioned(bottom: -48, left: -20, child: _GlowCircle(size: 140)),
          const Icon(Icons.fact_check_rounded, color: Colors.white, size: 76),
          Positioned(
            right: 18,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.18),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white.withOpacity(.35)),
              ),
              child: const Text('YOUR NEXT BEST SCORE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .8)),
            ),
          ),
        ],
      ),
    );

    // Keep the same open, left-aligned hero composition as HomeView.
    // The shared page shell already supplies the background and navigation.
    return Padding(
      padding: EdgeInsets.symmetric(vertical: mobile ? 10 : 18),
      child: mobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [copy, const SizedBox(height: 22), visual],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 6, child: copy),
                const SizedBox(width: 28),
                Expanded(flex: 5, child: visual),
              ],
            ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  const _SectionHeading({required this.eyebrow, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow, style: const TextStyle(color: Color(0xff086fe8), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
        const SizedBox(height: 5),
        Text(title, style: const TextStyle(color: Color(0xff092b70), fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: -.4)),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(color: Color(0xff496481), fontSize: 13, height: 1.5)),
      ],
    );
  }
}

class _MiniFeature extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MiniFeature({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.82),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xffc5e3ff)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: const Color(0xff086fe8)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Color(0xff092b70), fontSize: 11, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class _PrepInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  const _PrepInfoCard({required this.icon, required this.title, required this.detail});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 290,
      child: _HomeGlassSurface(
        padding: const EdgeInsets.all(18),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xff092b70), Color(0xff086fe8)]),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: Colors.white, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Color(0xff092b70), fontSize: 14, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text(detail, style: const TextStyle(color: Color(0xff496481), fontSize: 11, height: 1.45)),
          ])),
        ]),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;
  const _GlowCircle({required this.size});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(.08)),
  );
}

class _TestCard extends StatefulWidget {
  final String title;
  final String description;
  final int questions;
  final int minutes;
  final IconData icon;
  final String tag;

  const _TestCard({
    required this.title,
    required this.description,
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
        duration: const Duration(milliseconds: 220),
        transform: Matrix4.translationValues(0, hovered ? -5 : 0, 0),
        child: _HomeGlassSurface(
          padding: const EdgeInsets.all(20),
          borderColor: hovered ? const Color(0xff86c4ff) : const Color(0xffc5e3ff),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xff092b70), Color(0xff086fe8)]),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(widget.icon, color: Colors.white, size: 24),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(color: const Color(0xffe7f2ff), borderRadius: BorderRadius.circular(99)),
                  child: Text(widget.tag, style: const TextStyle(color: Color(0xff086fe8), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .8)),
                ),
              ]),
              const SizedBox(height: 17),
              Text(widget.title, style: const TextStyle(color: Color(0xff092b70), fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 7),
              Text(widget.description, style: const TextStyle(color: Color(0xff496481), fontSize: 12, height: 1.5)),
              const SizedBox(height: 17),
              Wrap(spacing: 16, runSpacing: 8, children: [
                _Meta(icon: Icons.quiz_outlined, text: '${widget.questions} questions'),
                _Meta(icon: Icons.schedule_rounded, text: '${widget.minutes} min'),
              ]),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.lock_outline_rounded, size: 17),
                  label: const Text('Coming soon'),
                  style: ElevatedButton.styleFrom(
                    disabledBackgroundColor: const Color(0xffe7f2ff),
                    disabledForegroundColor: const Color(0xff086fe8),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Meta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, color: const Color(0xff086fe8), size: 16),
    const SizedBox(width: 6),
    Text(text, style: const TextStyle(color: Color(0xff496481), fontSize: 12, fontWeight: FontWeight.w600)),
  ]);
}

class _HomeGlassSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color borderColor;
  const _HomeGlassSurface({required this.child, required this.padding, this.borderColor = const Color(0xffc5e3ff)});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 11, sigmaY: 11),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white.withOpacity(.88), const Color(0xffe7f2ff).withOpacity(.76)],
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: borderColor, width: 1.3),
            boxShadow: [
              BoxShadow(color: const Color(0xff086fe8).withOpacity(.09), blurRadius: 24, offset: const Offset(0, 10)),
            ],
          ),
          child: child,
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
    final urgent = seconds <= 10;
    return _HomeGlassSurface(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 10,
            children: [
              const Text('Quick knowledge check', style: TextStyle(color: Color(0xff092b70), fontSize: 19, fontWeight: FontWeight.w900)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                decoration: BoxDecoration(
                  color: urgent ? const Color(0xffffe9ed) : const Color(0xffe7f2ff),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.timer_outlined, size: 16, color: urgent ? const Color(0xffc62845) : const Color(0xff086fe8)),
                  const SizedBox(width: 6),
                  Text('${seconds}s remaining', style: TextStyle(color: urgent ? const Color(0xffc62845) : const Color(0xff092b70), fontWeight: FontWeight.w900)),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: const Color(0xffdcecff), valueColor: const AlwaysStoppedAnimation(Color(0xff086fe8))),
          ),
          const SizedBox(height: 9),
          Text('QUESTION ${questionIndex + 1} OF $questionCount', style: const TextStyle(color: Color(0xff496481), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 18),
          Text(question.$1, style: const TextStyle(color: Color(0xff092b70), fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          for (var i = 0; i < question.$2.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 9),
              decoration: BoxDecoration(
                color: selected == i ? const Color(0xffe7f2ff) : Colors.white.withOpacity(.72),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: selected == i ? const Color(0xff086fe8) : const Color(0xffdcecff), width: selected == i ? 1.5 : 1),
              ),
              child: RadioListTile<int>(
                value: i,
                groupValue: selected,
                activeColor: const Color(0xff086fe8),
                onChanged: (value) { if (value != null) onSelect(value); },
                title: Text(question.$2[i], style: const TextStyle(color: Color(0xff092b70), fontWeight: FontWeight.w600)),
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: selected < 0 ? null : onNext,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(questionIndex + 1 < questionCount ? 'Next question' : 'Finish quiz'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff086fe8),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xffcbdcf0),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
