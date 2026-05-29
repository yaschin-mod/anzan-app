import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../problem.dart';
import '../settings.dart';
import 'home_screen.dart';
import 'result_screen.dart';

const _kDark   = Color(0xFF0A0E1A);
const _kPanel  = Color(0xFF111827);
const _kAccent = Color(0xFF6366F1);

class QuizScreen extends StatefulWidget {
  final QuizParams params;
  final Settings settings;
  const QuizScreen({super.key, required this.params, required this.settings});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late Problem _problem;
  int _index = 0;
  int _correct = 0;
  int _streak = 0;
  bool _answered = false;
  bool _showResult = false;
  bool _isCorrect = false;
  String _correctAnswer = '';
  String _explanation = '';

  int _timeLeft = 60;
  int _timeTotal = 60;
  Timer? _timer;
  DateTime _startTime = DateTime.now();

  final _controller = TextEditingController();
  final _numFocus = FocusNode();
  final _denFocus = FocusNode();
  final _denController = TextEditingController();

  final List<Map<String, dynamic>> _log = [];

  @override
  void initState() {
    super.initState();
    _loadProblem();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _denController.dispose();
    _numFocus.dispose();
    _denFocus.dispose();
    super.dispose();
  }

  void _loadProblem() {
    final p = widget.params;
    int lv = p.level ?? (Random().nextInt(3) + 1);
    Problem prob;
    if (p.mode == 'random') {
      prob = generateRandom();
    } else if (p.mode == 'theme') {
      prob = generateProblem(p.categoryId!, lv);
    } else {
      prob = generateProblem(
          categories[Random().nextInt(categories.length)].id, lv);
    }
    setState(() {
      _problem = prob;
      _answered = false;
      _showResult = false;
      _controller.clear();
      _denController.clear();
    });
    _startTime = DateTime.now();
    final tl = widget.settings.getTimeLimit(prob.category, prob.level);
    _startTimer(tl);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _numFocus.requestFocus();
    });
  }

  void _startTimer(int seconds) {
    _timer?.cancel();
    setState(() { _timeLeft = seconds; _timeTotal = seconds; });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) {
        _timer?.cancel();
        if (!_answered) _timeUp();
      }
    });
  }

  void _timeUp() {
    if (_answered) return;
    _answered = true;
    _processResult(false, _problem.correctAnswerDisplay, _problem.explanation);
  }

  void _submit() {
    if (_answered) return;
    String input;
    if (_problem.answerType == 'fraction') {
      if (_controller.text.isEmpty || _denController.text.isEmpty) return;
      input = '${_controller.text}/${_denController.text}';
    } else {
      if (_controller.text.isEmpty) return;
      input = _controller.text;
    }
    _timer?.cancel();
    _answered = true;
    final ok = _problem.checkAnswer(input);
    _processResult(ok, _problem.correctAnswerDisplay, _problem.explanation);
  }

  void _processResult(bool correct, String answer, String expl) {
    final secs = DateTime.now().difference(_startTime).inSeconds;
    _log.add({
      'category': _problem.category,
      'categoryLabel': _problem.categoryLabel,
      'level': _problem.level,
      'timeSpent': secs,
      'correct': correct,
    });
    setState(() {
      _showResult = true;
      _isCorrect = correct;
      _correctAnswer = answer;
      _explanation = expl;
      if (correct) { _correct++; _streak++; }
      else { _streak = 0; }
    });
    if (_timeLeft <= 0) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) _next();
      });
    }
  }

  void _next() {
    _index++;
    if (_index >= widget.settings.problemCount) {
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => ResultScreen(
          correct: _correct,
          total: widget.settings.problemCount,
          log: _log,
          params: widget.params,
          settings: widget.settings,
        ),
      ));
    } else {
      _loadProblem();
    }
  }

  void _confirmQuit() {
    _timer?.cancel();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('⚠️ やめますか？',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        content: const Text('現在のスコアは保存されません',
            style: TextStyle(color: Color(0xFF94A3B8))),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _startTimer(_timeLeft.clamp(1, 9999));
            },
            child: const Text('続ける'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('やめる',
                style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
  }

  Color get _timerColor {
    final pct = _timeLeft / _timeTotal;
    if (pct > 0.5) return const Color(0xFF22C55E);
    if (pct > 0.25) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.settings.problemCount;
    return Scaffold(
      backgroundColor: _kDark,
      body: SafeArea(
        child: Column(children: [
          // Header
          Container(
            color: _kPanel,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(children: [
              // Timer circle
              SizedBox(
                width: 64, height: 64,
                child: Stack(alignment: Alignment.center, children: [
                  CustomPaint(
                    size: const Size(64, 64),
                    painter: _TimerPainter(
                      progress: _timeTotal > 0 ? _timeLeft / _timeTotal : 0,
                      color: _timerColor,
                    ),
                  ),
                  Text('$_timeLeft',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w900,
                          color: _timeLeft <= 5 ? const Color(0xFFEF4444) : Colors.white)),
                ]),
              ),
              const SizedBox(width: 12),
              // Progress
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('問題 ${_index + 1} / $total',
                      style: const TextStyle(
                          color: Color(0xFF94A3B8), fontSize: 12)),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (_index + 1) / total,
                      backgroundColor: const Color(0xFF1E293B),
                      valueColor: const AlwaysStoppedAnimation(_kAccent),
                      minHeight: 8,
                    ),
                  ),
                ],
              )),
              const SizedBox(width: 12),
              // Streak
              if (_streak >= 3)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFDC2626), Color(0xFFF97316)]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('🔥 $_streak',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
                ),
              const SizedBox(width: 8),
              // Quit
              IconButton(
                onPressed: _confirmQuit,
                icon: const Icon(Icons.close, color: Color(0xFF475569)),
                iconSize: 20,
              ),
            ]),
          ),
          // Problem card
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                // Category badge
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: _levelColor(_problem.level),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${_problem.categoryLabel}  Lv.${_problem.level}',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                ),
                // Problem box
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _showResult
                          ? (_isCorrect ? const Color(0xFF22C55E) : const Color(0xFFEF4444))
                          : const Color(0xFFE2E8F0),
                      width: 2,
                    ),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _problem.question,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A), height: 1.6),
                      ),
                      if (!_showResult) ...[
                        const SizedBox(height: 20),
                        _buildInput(),
                        const SizedBox(height: 16),
                        Row(children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _kAccent,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('確認する ›',
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 10),
                        _HintWidget(hint: _problem.hint),
                      ],
                    ],
                  ),
                ),
                // Result
                if (_showResult) ...[
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: _isCorrect
                          ? const Color(0xFFF0FDF4)
                          : const Color(0xFFFFF1F2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _isCorrect
                            ? const Color(0xFF22C55E)
                            : const Color(0xFFEF4444),
                        width: 2,
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [
                          Text(_isCorrect ? '✅' : '❌',
                              style: const TextStyle(fontSize: 24)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(
                            _isCorrect ? '正解！' : '不正解… 正解: $_correctAnswer',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800,
                                color: _isCorrect
                                    ? const Color(0xFF15803D)
                                    : const Color(0xFFDC2626)),
                          )),
                        ]),
                        if (_explanation.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(_explanation,
                              style: const TextStyle(
                                  fontSize: 13, color: Color(0xFF475569))),
                        ],
                        const SizedBox(height: 14),
                        ElevatedButton(
                          onPressed: _next,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF22C55E),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('次の問題 →',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildInput() {
    if (_problem.answerType == 'fraction') {
      return Row(children: [
        Expanded(
          child: TextField(
            controller: _controller,
            focusNode: _numFocus,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: _inputDeco('分子'),
            style: const TextStyle(fontSize: 20, color: Color(0xFF0F172A)),
            onSubmitted: (_) => _denFocus.requestFocus(),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text('/', style: TextStyle(fontSize: 28, color: Color(0xFF94A3B8))),
        ),
        Expanded(
          child: TextField(
            controller: _denController,
            focusNode: _denFocus,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: _inputDeco('分母'),
            style: const TextStyle(fontSize: 20, color: Color(0xFF0F172A)),
            onSubmitted: (_) => _submit(),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(left: 8),
          child: Text('（既約分数）',
              style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
        ),
      ]);
    }
    return TextField(
      controller: _controller,
      focusNode: _numFocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      textAlign: TextAlign.center,
      decoration: _inputDeco('答えを入力'),
      style: const TextStyle(fontSize: 20, color: Color(0xFF0F172A)),
      onSubmitted: (_) => _submit(),
    );
  }

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
    filled: true,
    fillColor: const Color(0xFFF8FAFC),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 2)),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 2)),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _kAccent, width: 2)),
  );
}

Color _levelColor(int lv) {
  return lv == 1 ? const Color(0xFF166534) : lv == 2 ? const Color(0xFF92400E) : const Color(0xFF991B1B);
}

// ── Timer painter ─────────────────────────────────────────────────────────────

class _TimerPainter extends CustomPainter {
  final double progress;
  final Color color;
  const _TimerPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2, r = size.width / 2 - 4;
    final track = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    final arc = Paint()
      ..color = color
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(Offset(cx, cy), r, track);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      -pi / 2,
      2 * pi * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_TimerPainter old) =>
      old.progress != progress || old.color != color;
}

// ── Hint widget ──────────────────────────────────────────────────────────────

class _HintWidget extends StatefulWidget {
  final String hint;
  const _HintWidget({required this.hint});

  @override
  State<_HintWidget> createState() => _HintWidgetState();
}

class _HintWidgetState extends State<_HintWidget> {
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      GestureDetector(
        onTap: () => setState(() => _show = !_show),
        child: const Text('💡 ヒント',
            style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
      ),
      if (_show) ...[
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Text(widget.hint,
              style: const TextStyle(fontSize: 13, color: Color(0xFF475569))),
        ),
      ],
    ]);
  }
}
