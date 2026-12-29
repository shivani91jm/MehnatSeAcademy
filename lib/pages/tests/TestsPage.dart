import 'package:flutter/material.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';
import 'package:mehnatse_product/pages/tests/CoursePracticeTestsPage.dart';

class TestsPage extends StatefulWidget {
  const TestsPage({super.key});
  @override
  State<TestsPage> createState() => _TestsPageState();
}

class _TestsPageState extends State<TestsPage> {
  static const _questions = <_Question>[
    _Question('Which habit is most helpful for steady learning?', ['Studying only before an exam', 'A regular study routine', 'Skipping revision', 'Avoiding practice'], 1, 'A regular routine makes learning consistent and easier to review.'),
    _Question('What should you do after making a mistake in a practice test?', ['Ignore it', 'Memorise the option only', 'Understand the reason and revise', 'Stop attempting tests'], 2, 'Reviewing why an answer was incorrect helps strengthen understanding.'),
    _Question('Which method helps you manage a timed assessment?', ['Spend all time on one question', 'Read instructions and pace yourself', 'Submit without checking', 'Keep changing every answer'], 1, 'Read the instructions, manage time and review when possible.'),
    _Question('What is a useful way to track improvement?', ['Compare only with others', 'Avoid checking results', 'Review scores and mistakes over time', 'Attempt fewer questions'], 2, 'Looking at scores and mistakes over multiple attempts helps reveal progress.'),
    _Question('When a topic feels difficult, what is a constructive next step?', ['Give up immediately', 'Break it into smaller parts and practise', 'Avoid asking questions', 'Rush through it'], 1, 'Breaking a difficult topic into smaller steps makes it more manageable.'),
  ];

  bool started = false;
  bool submitted = false;
  int current = 0;
  final Map<int, int> answers = {};
  List<Map<String, dynamic>> history = [];
  bool loadingHistory = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final result = await DemoSessionStore.testAttempts();
    if (!mounted) return;
    setState(() { history = result; loadingHistory = false; });
  }

  int get score => _questions.asMap().entries.where((entry) => answers[entry.key] == entry.value.answer).length;
  int get attempted => answers.length;
  double get percentage => score * 100 / _questions.length;

  void _start() => setState(() {
    started = true; submitted = false; current = 0; answers.clear();
  });

  Future<void> _submit() async {
    if (submitted) return;
    final result = score;
    final attempt = <String, dynamic>{
      'testTitle': 'Learning Skills Practice',
      'score': result,
      'total': _questions.length,
      'percentage': (result * 100 / _questions.length).round(),
      'attempted': attempted,
      'date': DateTime.now().toIso8601String(),
      'badgeName': _badgeFor((result * 100 / _questions.length).round()),
      'review': _questions.asMap().entries.map((entry) {
        final selected = answers[entry.key];
        return {
          'question': entry.value.prompt,
          'selected': selected == null ? 'Not answered' : entry.value.options[selected],
          'correct': entry.value.options[entry.value.answer],
          'isCorrect': selected == entry.value.answer,
          'explanation': entry.value.explanation,
        };
      }).toList(),
    };
    await DemoSessionStore.saveTestAttempt(attempt);
    if (!mounted) return;
    setState(() => submitted = true);
    await _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return CoursePageShell(
      title: 'Mock Tests & Practice',
      glassContent: false,
      showHero: false,
      content: LayoutBuilder(builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _hero(compact),
          const SizedBox(height: 16),
          _subjectTests(compact),
          const SizedBox(height: 20),
          if (!started) _testOverview(compact)
          else if (!submitted) _questionView(compact)
          else _resultView(compact),
          const SizedBox(height: 28),
          _historySection(compact),
          const SizedBox(height: 10),
          const Text('Development preview: this practice test and its scores are stored locally on this device. They are not submitted to the academy server.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xff64748b), fontSize: 11, height: 1.5)),
        ]);
      }),
    );
  }

  Widget _subjectTests(bool compact) {
    final tests = ['Physics Fundamentals', 'Mathematics Basics', 'Chemistry Basics'];
    return _panel(Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Subject practice tests', style: TextStyle(color: Color(0xff172554), fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        const Text('Choose a subject to attempt a focused question set.', style: TextStyle(color: Color(0xff64748b), fontSize: 12)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: tests.map((title) => OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => CoursePracticeTestsPage(courseId: 0, courseTitle: title),
            )),
            icon: const Icon(Icons.play_circle_outline_rounded),
            label: Text(title),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xff3155d9),
              side: const BorderSide(color: Color(0xffc7d2fe)),
              padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16, vertical: 13),
            ),
          )).toList(),
        ),
      ],
    ));
  }

  Widget _hero(bool compact) => Container(
    padding: EdgeInsets.all(compact ? 20 : 28),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: const LinearGradient(colors: [Color(0xff172554), Color(0xff3155d9)])),
    child: Row(children: [
      Container(width: 54, height: 54, decoration: BoxDecoration(color: Colors.white.withOpacity(.14), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.fact_check_rounded, color: Color(0xffffd45c), size: 29)),
      const SizedBox(width: 16),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Practice. Review. Improve.', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
        SizedBox(height: 5),
        Text('Attempt a short practice set and keep track of your results.', style: TextStyle(color: Colors.white70, height: 1.45, fontSize: 13)),
      ])),
    ]),
  );

  Widget _testOverview(bool compact) => _panel(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Row(children: [
      const Expanded(child: Text('Learning Skills Practice', style: TextStyle(color: Color(0xff172554), fontSize: 20, fontWeight: FontWeight.w900))),
      _tag('DEMO TEST'),
    ]),
    const SizedBox(height: 16),
    Wrap(spacing: 18, runSpacing: 12, children: const [
      _Meta(icon: Icons.help_outline, label: '5 questions'),
      _Meta(icon: Icons.timer_outlined, label: 'No time limit'),
      _Meta(icon: Icons.emoji_events_outlined, label: '5 marks'),
      _Meta(icon: Icons.check_circle_outline, label: 'Instant result'),
    ]),
    const SizedBox(height: 14),
    const Text('Answer each question, submit your attempt and review the correct answers with explanations. Your score history is saved locally for this demo.', style: TextStyle(color: Color(0xff64748b), height: 1.6, fontSize: 13)),
    const SizedBox(height: 20),
    Align(alignment: compact ? Alignment.center : Alignment.centerLeft, child: ElevatedButton.icon(onPressed: _start, icon: const Icon(Icons.play_arrow_rounded), label: const Text('Start practice test'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff3155d9), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))))),
  ]));

  Widget _questionView(bool compact) {
    final q = _questions[current];
    return _panel(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text('Question ${current + 1} of ${_questions.length}', style: const TextStyle(color: Color(0xff3155d9), fontWeight: FontWeight.w900))),
        Text('${answers.length}/${_questions.length} answered', style: const TextStyle(color: Color(0xff64748b), fontSize: 12)),
      ]),
      const SizedBox(height: 10),
      ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: (current + 1) / _questions.length, minHeight: 7, backgroundColor: const Color(0xffe2e8f0), color: const Color(0xff3155d9))),
      const SizedBox(height: 22),
      Text(q.prompt, style: const TextStyle(color: Color(0xff172554), fontSize: 18, height: 1.4, fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      ...List.generate(q.options.length, (index) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: () => setState(() => answers[current] = index),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
            decoration: BoxDecoration(color: answers[current] == index ? const Color(0xffeef2ff) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: answers[current] == index ? const Color(0xff3155d9) : const Color(0xffdbe3ef), width: answers[current] == index ? 1.6 : 1)),
            child: Row(children: [
              Icon(answers[current] == index ? Icons.radio_button_checked : Icons.radio_button_off, color: answers[current] == index ? const Color(0xff3155d9) : const Color(0xff94a3b8)),
              const SizedBox(width: 12),
              Expanded(child: Text(q.options[index], style: const TextStyle(color: Color(0xff334155), fontSize: 13, fontWeight: FontWeight.w600))),
            ]),
          ),
        ),
      )),
      const SizedBox(height: 12),
      Row(children: [
        OutlinedButton(onPressed: current == 0 ? null : () => setState(() => current--), child: const Text('Previous')),
        const Spacer(),
        if (current < _questions.length - 1)
          ElevatedButton(onPressed: () => setState(() => current++), style: _primaryStyle, child: const Text('Next'))
        else
          ElevatedButton(onPressed: _submit, style: _primaryStyle, child: const Text('Submit test')),
      ]),
    ]));
  }

  Widget _resultView(bool compact) => _panel(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const Icon(Icons.emoji_events_rounded, color: Color(0xffd39b16), size: 54),
    const SizedBox(height: 8),
    const Text('Your practice result', textAlign: TextAlign.center, style: TextStyle(color: Color(0xff172554), fontSize: 22, fontWeight: FontWeight.w900)),
    const SizedBox(height: 8),
    Text('$score / ${_questions.length}', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xff3155d9), fontSize: 34, fontWeight: FontWeight.w900)),
    Text('${percentage.toStringAsFixed(0)}%  •  $attempted attempted', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xff64748b), fontWeight: FontWeight.w700)),
    const SizedBox(height: 10),
    Center(child: _tag(_badgeFor(percentage.round()).toUpperCase())),
    const SizedBox(height: 20),
    ...List.generate(_questions.length, (i) {
      final q = _questions[i];
      final correct = answers[i] == q.answer;
      return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: correct ? const Color(0xfff0fdf4) : const Color(0xfffff7ed), borderRadius: BorderRadius.circular(14), border: Border.all(color: correct ? const Color(0xffbbf7d0) : const Color(0xfffed7aa))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(correct ? Icons.check_circle : Icons.info_outline, color: correct ? const Color(0xff15803d) : const Color(0xffc2410c), size: 18), const SizedBox(width: 8), Expanded(child: Text('Q${i + 1}. ${q.prompt}', style: const TextStyle(color: Color(0xff334155), fontWeight: FontWeight.w800, fontSize: 12)))]),
        const SizedBox(height: 6),
        Text('Correct answer: ${q.options[q.answer]}', style: const TextStyle(color: Color(0xff166534), fontSize: 12, fontWeight: FontWeight.w700)),
        Text(q.explanation, style: const TextStyle(color: Color(0xff64748b), fontSize: 12, height: 1.4)),
      ]));
    }),
    const SizedBox(height: 12),
    Align(alignment: compact ? Alignment.center : Alignment.centerLeft, child: ElevatedButton.icon(onPressed: _start, icon: const Icon(Icons.refresh), label: const Text('Try again'), style: _primaryStyle)),
  ]));

  Widget _historySection(bool compact) => _panel(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const Text('Your test history', style: TextStyle(color: Color(0xff172554), fontSize: 19, fontWeight: FontWeight.w900)),
    const SizedBox(height: 5),
    const Text('Previous attempts saved on this device', style: TextStyle(color: Color(0xff64748b), fontSize: 12)),
    const SizedBox(height: 14),
    if (loadingHistory) const Center(child: CircularProgressIndicator())
    else if (history.isEmpty) const Text('No attempts yet. Complete the practice test to see your score here.', style: TextStyle(color: Color(0xff64748b), height: 1.5))
    else ...history.map((attempt) {
      final scoreValue = int.tryParse(attempt['score'].toString()) ?? 0;
      final total = int.tryParse(attempt['total'].toString()) ?? 0;
      final percent = int.tryParse(attempt['percentage'].toString()) ?? 0;
      final date = DateTime.tryParse(attempt['date']?.toString() ?? '')?.toLocal();
      return ListTile(contentPadding: EdgeInsets.zero, leading: CircleAvatar(backgroundColor: const Color(0xffeef2ff), child: Text('$percent%', style: const TextStyle(color: Color(0xff3155d9), fontSize: 11, fontWeight: FontWeight.w900))), title: Text(attempt['testTitle']?.toString() ?? 'Practice test', style: const TextStyle(color: Color(0xff172554), fontWeight: FontWeight.w800, fontSize: 13)), subtitle: Text(date == null ? 'Previous attempt' : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}  •  ${attempt['attempted'] ?? 0} attempted', style: const TextStyle(color: Color(0xff64748b), fontSize: 11)), trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [Text('$scoreValue/$total', style: const TextStyle(color: Color(0xff3155d9), fontWeight: FontWeight.w900)), Text(attempt['badgeName']?.toString() ?? 'No badge', style: const TextStyle(color: Color(0xffa16b08), fontSize: 9, fontWeight: FontWeight.w800))]), onTap: () => _showAttemptDetails(attempt));
    }),
  ]));

  String _badgeFor(int percentage) {
    if (percentage >= 90) return 'Gold Scholar';
    if (percentage >= 75) return 'Silver Achiever';
    if (percentage >= 50) return 'Bronze Learner';
    return 'Keep Practising';
  }

  void _showAttemptDetails(Map<String, dynamic> attempt) {
    final review = (attempt['review'] as List? ?? const []).whereType<Map>().toList();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(attempt['testTitle']?.toString() ?? 'Previous test result'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Score: ${attempt['score']}/${attempt['total']} • ${attempt['percentage']}%'),
              Text('Badge: ${attempt['badgeName'] ?? 'None'}'),
              const SizedBox(height: 12),
              if (review.isEmpty) const Text('Detailed answer review was not saved for this older attempt.'),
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

  Widget _tag(String text) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xfffff7db), borderRadius: BorderRadius.circular(30)), child: Text(text, style: const TextStyle(color: Color(0xff946200), fontSize: 10, fontWeight: FontWeight.w900)));
  Widget _panel(Widget child) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(width: double.infinity, padding: const EdgeInsets.all(22), decoration: BoxDecoration(
      color: (dark ? const Color(0xcc102b4b) : Colors.white).withOpacity(.94),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: dark ? const Color(0x665e91c8) : const Color(0xffdbeafe)),
      boxShadow: [BoxShadow(color: const Color(0xff3155d9).withOpacity(.06), blurRadius: 22, offset: const Offset(0, 8))],
    ), child: child);
  }
  ButtonStyle get _primaryStyle => ElevatedButton.styleFrom(backgroundColor: const Color(0xff3155d9), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)));
}

class _Question {
  final String prompt; final List<String> options; final int answer; final String explanation;
  const _Question(this.prompt, this.options, this.answer, this.explanation);
}

class _Meta extends StatelessWidget {
  final IconData icon; final String label;
  const _Meta({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: const Color(0xff3155d9), size: 17), const SizedBox(width: 6), Text(label, style: const TextStyle(color: Color(0xff475569), fontSize: 12, fontWeight: FontWeight.w600))]);
}
