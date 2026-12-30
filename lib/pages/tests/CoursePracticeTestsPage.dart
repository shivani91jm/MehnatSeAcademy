import 'package:flutter/material.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';

class CoursePracticeTestsPage extends StatefulWidget {
  final int courseId;
  final String courseTitle;

  const CoursePracticeTestsPage({
    super.key,
    required this.courseId,
    required this.courseTitle,
  });

  @override
  State<CoursePracticeTestsPage> createState() => _CoursePracticeTestsPageState();
}

class _CoursePracticeTestsPageState extends State<CoursePracticeTestsPage> {
  late final List<_PracticeQuestion> _questions;
  final Map<int, int> _answers = {};
  List<Map<String, dynamic>> _history = [];
  bool _loadingHistory = true;
  bool _submitted = false;
  bool _isSubmitting = false;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _questions = _questionsFor(widget.courseTitle);
    _loadHistory();
  }

  List<_PracticeQuestion> _questionsFor(String title) {
    final value = title.toLowerCase();
    if (value.contains('physics')) {
      return const [
        _PracticeQuestion('What is the SI unit of force?', ['Joule', 'Newton', 'Watt', 'Pascal'], 1, 'Force is measured in newtons (N).'),
        _PracticeQuestion('Which law explains inertia?', ['Newton’s first law', 'Newton’s second law', 'Newton’s third law', 'Ohm’s law'], 0, 'Newton’s first law is also called the law of inertia.'),
        _PracticeQuestion('What is the speed of light in vacuum approximately?', ['3 × 10⁶ m/s', '3 × 10⁸ m/s', '3 × 10¹⁰ m/s', '300 m/s'], 1, 'The speed of light in vacuum is approximately 3 × 10⁸ metres per second.'),
        _PracticeQuestion('Which quantity is measured in joules?', ['Power', 'Energy', 'Force', 'Pressure'], 1, 'The joule is the SI unit of work and energy.'),
        _PracticeQuestion('What happens to current if resistance increases while voltage stays constant?', ['It increases', 'It decreases', 'It stays the same', 'It becomes zero in every case'], 1, 'Ohm’s law gives I = V/R, so current decreases when resistance increases at fixed voltage.'),
      ];
    }
    if (value.contains('math')) {
      return const [
        _PracticeQuestion('What is the value of 12 × 8?', ['86', '92', '96', '108'], 2, '12 multiplied by 8 equals 96.'),
        _PracticeQuestion('What is the sum of the angles in a triangle?', ['90°', '180°', '270°', '360°'], 1, 'The interior angles of a Euclidean triangle add up to 180 degrees.'),
        _PracticeQuestion('What is the square root of 144?', ['10', '11', '12', '14'], 2, '12 × 12 = 144.'),
        _PracticeQuestion('Solve: 3x = 21.', ['5', '6', '7', '8'], 2, 'Divide both sides by 3 to get x = 7.'),
        _PracticeQuestion('Which fraction is equivalent to 1/2?', ['2/3', '3/5', '4/8', '5/8'], 2, 'Multiplying numerator and denominator of 1/2 by 4 gives 4/8.'),
      ];
    }
    if (value.contains('chem')) {
      return const [
        _PracticeQuestion('What is the chemical symbol for oxygen?', ['Ox', 'O', 'Og', 'Oy'], 1, 'The chemical symbol for oxygen is O.'),
        _PracticeQuestion('What is the pH of a neutral solution at 25°C?', ['0', '5', '7', '14'], 2, 'A neutral aqueous solution has a pH of 7 at 25°C.'),
        _PracticeQuestion('Which particle has a negative charge?', ['Proton', 'Neutron', 'Electron', 'Nucleus'], 2, 'Electrons carry a negative electric charge.'),
        _PracticeQuestion('What is H₂O commonly known as?', ['Hydrogen peroxide', 'Water', 'Oxygen', 'Salt'], 1, 'H₂O is the chemical formula for water.'),
        _PracticeQuestion('Which gas is released in photosynthesis?', ['Carbon dioxide', 'Nitrogen', 'Oxygen', 'Hydrogen'], 2, 'Plants release oxygen during photosynthesis.'),
      ];
    }
    return const [
      _PracticeQuestion('Which habit supports consistent learning?', ['A regular study routine', 'Skipping revision', 'Only studying before exams', 'Avoiding practice'], 0, 'A regular routine supports steady progress.'),
      _PracticeQuestion('What is a useful way to learn from mistakes?', ['Ignore them', 'Review the explanation', 'Stop practising', 'Memorise only the option'], 1, 'Understanding the reason behind an error helps learning.'),
      _PracticeQuestion('What should you do before starting a test?', ['Read the instructions', 'Submit immediately', 'Skip every question', 'Close the test'], 0, 'Read the instructions and understand the time and marking rules.'),
      _PracticeQuestion('How can you track improvement?', ['Avoid results', 'Review previous scores', 'Compare only with others', 'Attempt fewer questions'], 1, 'Comparing your own attempts over time helps identify progress.'),
      _PracticeQuestion('What is a good response to a difficult topic?', ['Give up', 'Break it into smaller parts', 'Avoid questions', 'Rush through it'], 1, 'Breaking a topic into smaller steps makes it easier to understand.'),
    ];
  }

  Future<void> _loadHistory() async {
    try {
      final attempts = await DemoSessionStore.testAttempts(courseId: widget.courseId);
      if (!mounted) return;
      setState(() => _history = attempts);
    } catch (_) {
      if (!mounted) return;
      setState(() => _history = []);
    } finally {
      if (mounted) setState(() => _loadingHistory = false);
    }
  }

  int get _score => _questions.asMap().entries
      .where((entry) => _answers[entry.key] == entry.value.answer)
      .length;

  String _badgeFor(int percentage) {
    if (percentage >= 90) return 'Gold Scholar';
    if (percentage >= 75) return 'Silver Achiever';
    if (percentage >= 50) return 'Bronze Learner';
    return 'Keep Practising';
  }

  IconData _badgeIcon(int percentage) {
    if (percentage >= 90) return Icons.workspace_premium_rounded;
    if (percentage >= 75) return Icons.military_tech_rounded;
    if (percentage >= 50) return Icons.verified_rounded;
    return Icons.school_rounded;
  }

  Future<void> _submit() async {
    if (_submitted || _isSubmitting) return;
    setState(() => _isSubmitting = true);
    final percentage = (_score * 100 / _questions.length).round();
    final review = _questions.asMap().entries.map((entry) {
      final selected = _answers[entry.key];
      return {
        'question': entry.value.prompt,
        'selected': selected == null ? 'Not answered' : entry.value.options[selected],
        'correct': entry.value.options[entry.value.answer],
        'isCorrect': selected == entry.value.answer,
        'explanation': entry.value.explanation,
      };
    }).toList();

    try {
      await DemoSessionStore.saveTestAttempt({
      'courseId': widget.courseId,
      'courseTitle': widget.courseTitle,
      'testTitle': '${widget.courseTitle} Practice Test',
      'score': _score,
      'total': _questions.length,
      'percentage': percentage,
      'attempted': _answers.length,
      'date': DateTime.now().toIso8601String(),
      'badgeName': _badgeFor(percentage),
      'review': review,
      });
      if (!mounted) return;
      setState(() {
        _submitted = true;
        _isSubmitting = false;
      });
      await _loadHistory();
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save this attempt. Please try again.')),
      );
    }
  }

  void _restart() {
    setState(() {
      _answers.clear();
      _current = 0;
      _submitted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CoursePageShell(
      title: 'Course Practice Test',
      glassContent: false,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _introCard(),
          const SizedBox(height: 18),
          if (!_submitted) _questionCard() else _resultCard(),
          const SizedBox(height: 22),
          _historyCard(),
          const SizedBox(height: 12),
          const Text(
            'Development preview: attempts and badges are saved locally on this device. They are not submitted to the academy server.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xff64748b), fontSize: 11, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _introCard() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.courseTitle, style: TextStyle(color: dark ? Colors.white : const Color(0xff172554), fontSize: 21, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          Text('Check your understanding with this course-specific practice set.', style: TextStyle(color: dark ? const Color(0xffcad8ee) : const Color(0xff64748b), height: 1.5)),
          const SizedBox(height: 14),
          const Wrap(
            spacing: 16,
            runSpacing: 10,
            children: [
              _Meta(icon: Icons.help_outline_rounded, label: '5 questions'),
              _Meta(icon: Icons.timer_outlined, label: 'No time limit'),
              _Meta(icon: Icons.emoji_events_outlined, label: 'Instant score and badge'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _questionCard() {
    final q = _questions[_current];
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _panel(Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Expanded(child: Text('Question ${_current + 1} of ${_questions.length}', style: const TextStyle(color: Color(0xff4f63d8), fontWeight: FontWeight.w900))),
          Text('${_answers.length}/${_questions.length} answered', style: TextStyle(color: dark ? const Color(0xffcad8ee) : const Color(0xff64748b), fontSize: 12)),
        ]),
        const SizedBox(height: 10),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: (_current + 1) / _questions.length, minHeight: 7, color: const Color(0xff4f63d8))),
        const SizedBox(height: 20),
        Text(q.prompt, style: TextStyle(color: dark ? Colors.white : const Color(0xff172554), fontSize: 18, fontWeight: FontWeight.w800, height: 1.4)),
        const SizedBox(height: 16),
        ...List.generate(q.options.length, (index) {
          final selected = _answers[_current] == index;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => setState(() => _answers[_current] = index),
              borderRadius: BorderRadius.circular(13),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xff3155d9).withOpacity(.12) : (dark ? const Color(0xff173454) : Colors.white),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: selected ? const Color(0xff6687ff) : (dark ? const Color(0xff42658b) : const Color(0xffdbe3ef))),
                ),
                child: Row(children: [
                  Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: const Color(0xff4f63d8)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(q.options[index], style: TextStyle(color: dark ? Colors.white : const Color(0xff334155), fontWeight: FontWeight.w600))),
                ]),
              ),
            ),
          );
        }),
        const SizedBox(height: 10),
        Row(children: [
          OutlinedButton(onPressed: _current == 0 ? null : () => setState(() => _current--), child: const Text('Previous')),
          const Spacer(),
          if (_current < _questions.length - 1)
            ElevatedButton(onPressed: () => setState(() => _current++), style: _buttonStyle, child: const Text('Next'))
          else
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: _buttonStyle,
              child: _isSubmitting
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Submit test'),
            ),
        ]),
      ],
    ));
  }

  Widget _resultCard() {
    final percentage = (_score * 100 / _questions.length).round();
    final badge = _badgeFor(percentage);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _panel(Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(_badgeIcon(percentage), color: const Color(0xffffc247), size: 58),
        const SizedBox(height: 8),
        Text('Test completed', textAlign: TextAlign.center, style: TextStyle(color: dark ? Colors.white : const Color(0xff172554), fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text('$_score / ${_questions.length}', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xff4f63d8), fontSize: 34, fontWeight: FontWeight.w900)),
        Text('$percentage% • ${_answers.length} answered', textAlign: TextAlign.center, style: TextStyle(color: dark ? const Color(0xffcad8ee) : const Color(0xff64748b), fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Center(child: _badgeChip(badge, percentage)),
        const SizedBox(height: 18),
        ...List.generate(_questions.length, (i) {
          final q = _questions[i];
          final correct = _answers[i] == q.answer;
          return Container(
            margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: dark ? const Color(0xff173454) : const Color(0xfff8fafc), borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Q${i + 1}. ${q.prompt}', style: TextStyle(color: dark ? Colors.white : const Color(0xff334155), fontWeight: FontWeight.w800, fontSize: 12)),
              const SizedBox(height: 5),
              Text('Your answer: ${_answers[i] == null ? 'Not answered' : q.options[_answers[i]!]}', style: TextStyle(color: correct ? const Color(0xff16a36a) : const Color(0xffd97706), fontSize: 12)),
              Text('Correct answer: ${q.options[q.answer]}', style: const TextStyle(color: Color(0xff16a36a), fontSize: 12, fontWeight: FontWeight.w700)),
              Text(q.explanation, style: TextStyle(color: dark ? const Color(0xffcad8ee) : const Color(0xff64748b), fontSize: 12, height: 1.4)),
            ]),
          );
        }),
        Align(alignment: Alignment.centerLeft, child: ElevatedButton.icon(onPressed: _restart, icon: const Icon(Icons.refresh_rounded), label: const Text('Try again'), style: _buttonStyle)),
      ],
    ));
  }

  Widget _historyCard() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _panel(Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Previous test results', style: TextStyle(color: dark ? Colors.white : const Color(0xff172554), fontSize: 19, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text('Your earlier attempts for this course', style: TextStyle(color: dark ? const Color(0xffcad8ee) : const Color(0xff64748b), fontSize: 12)),
        const SizedBox(height: 12),
        if (_loadingHistory) const Center(child: CircularProgressIndicator())
        else if (_history.isEmpty) Text('No previous attempts yet. Complete this test to build your history.', style: TextStyle(color: dark ? const Color(0xffcad8ee) : const Color(0xff64748b), height: 1.5))
        else ..._history.map((attempt) {
          final score = attempt['score'] ?? 0;
          final total = attempt['total'] ?? 0;
          final percent = attempt['percentage'] ?? 0;
          final date = DateTime.tryParse(attempt['date']?.toString() ?? '')?.toLocal();
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(backgroundColor: const Color(0xffeef2ff), child: Text('$percent%', style: const TextStyle(color: Color(0xff3155d9), fontSize: 11, fontWeight: FontWeight.w900))),
            title: Text(attempt['testTitle']?.toString() ?? 'Course test', style: TextStyle(color: dark ? Colors.white : const Color(0xff172554), fontWeight: FontWeight.w800, fontSize: 13)),
            subtitle: Text(date == null ? 'Previous attempt' : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}', style: TextStyle(color: dark ? const Color(0xffcad8ee) : const Color(0xff64748b), fontSize: 11)),
            trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('$score/$total', style: const TextStyle(color: Color(0xff3155d9), fontWeight: FontWeight.w900)),
              Text(attempt['badgeName']?.toString() ?? 'No badge', style: const TextStyle(color: Color(0xffa16b08), fontSize: 9, fontWeight: FontWeight.w800)),
            ]),
            onTap: () => _showSavedResult(attempt),
          );
        }),
      ],
    ));
  }

  void _showSavedResult(Map<String, dynamic> attempt) {
    final review = (attempt['review'] as List? ?? const []).whereType<Map>().toList();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(attempt['testTitle']?.toString() ?? 'Previous result'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Score: ${attempt['score']}/${attempt['total']} • ${attempt['percentage']}%'),
              Text('Badge: ${attempt['badgeName'] ?? 'None'}'),
              const SizedBox(height: 12),
              ...review.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text('${item['question']}\nYour answer: ${item['selected']}\nCorrect: ${item['correct']}\n${item['explanation']}'),
              )),
            ]),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  Widget _badgeChip(String label, int percentage) {
    final color = percentage >= 90 ? const Color(0xffd69e22) : percentage >= 75 ? const Color(0xff64748b) : percentage >= 50 ? const Color(0xffa66b3d) : const Color(0xff64748b);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
      decoration: BoxDecoration(color: color.withOpacity(.13), borderRadius: BorderRadius.circular(30), border: Border.all(color: color.withOpacity(.45))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(_badgeIcon(percentage), color: color, size: 18), const SizedBox(width: 7), Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w900))]),
    );
  }

  Widget _panel(Widget child) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark ? const Color(0xcc102b4b) : Colors.white.withOpacity(.95),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: dark ? const Color(0xff42658b) : const Color(0xffdbeafe)),
      ),
      child: child,
    );
  }

  ButtonStyle get _buttonStyle => ElevatedButton.styleFrom(
    backgroundColor: const Color(0xff3155d9),
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
}

class _PracticeQuestion {
  final String prompt;
  final List<String> options;
  final int answer;
  final String explanation;

  const _PracticeQuestion(this.prompt, this.options, this.answer, this.explanation);
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Meta({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: const Color(0xff3155d9), size: 17),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: Color(0xff475569), fontSize: 12, fontWeight: FontWeight.w600)),
    ],
  );
}
