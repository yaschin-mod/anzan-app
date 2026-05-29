import 'package:flutter/material.dart';
import '../settings.dart';
import 'home_screen.dart';
import 'quiz_screen.dart';

const _kDark   = Color(0xFF0A0E1A);
const _kPanel  = Color(0xFF111827);
const _kAccent = Color(0xFF6366F1);

class ResultScreen extends StatefulWidget {
  final int correct, total;
  final List<Map<String, dynamic>> log;
  final QuizParams params;
  final Settings settings;
  const ResultScreen({
    super.key,
    required this.correct,
    required this.total,
    required this.log,
    required this.params,
    required this.settings,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late final List<AnimationController> _starControllers;
  late final List<Animation<double>> _starAnims;
  late final AnimationController _scoreController;
  late final Animation<int> _scoreAnim;

  @override
  void initState() {
    super.initState();
    final pct = widget.correct / widget.total;
    final stars = pct >= 0.9 ? 3 : pct >= 0.6 ? 2 : 1;

    _starControllers = List.generate(3, (_) =>
        AnimationController(duration: const Duration(milliseconds: 500), vsync: this));
    _starAnims = _starControllers.map((c) =>
        CurvedAnimation(parent: c, curve: Curves.elasticOut)).toList();

    _scoreController = AnimationController(
        duration: const Duration(milliseconds: 800), vsync: this);
    _scoreAnim = IntTween(begin: 0, end: widget.correct)
        .animate(CurvedAnimation(parent: _scoreController, curve: Curves.easeOut));

    Future.delayed(const Duration(milliseconds: 300), () {
      _scoreController.forward();
    });
    for (int i = 0; i < stars; i++) {
      Future.delayed(Duration(milliseconds: 400 + i * 200), () {
        if (mounted) _starControllers[i].forward();
      });
    }
  }

  @override
  void dispose() {
    for (final c in _starControllers) c.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pct = widget.correct / widget.total;
    final String grade, sub;
    if (pct >= 0.9)      { grade = '🏆 パーフェクト！';   sub = '圧倒的！もう一段上のレベルにも挑戦だ！'; }
    else if (pct >= 0.7) { grade = '🔥 惜しい！';        sub = 'あと少しで完全制覇！もう一戦どうだ？'; }
    else if (pct >= 0.5) { grade = '😤 まだまだ！';      sub = '半分突破！次はもっと上を狙え！'; }
    else                 { grade = '💪 リベンジしろ！';   sub = '負けたまま終わるな！もう一度挑戦！'; }

    // Stats
    final correctLog = widget.log.where((r) => r['correct'] as bool).toList();
    final avgAll = widget.log.isEmpty ? 0.0
        : widget.log.map((r) => r['timeSpent'] as int).reduce((a, b) => a + b) / widget.log.length;
    final avgCorr = correctLog.isEmpty ? null
        : correctLog.map((r) => r['timeSpent'] as int).reduce((a, b) => a + b) / correctLog.length;

    return Scaffold(
      backgroundColor: _kDark,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        title: const Text('結果',
            style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            // Stars
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (int i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ScaleTransition(
                    scale: _starAnims[i],
                    child: const Text('⭐', style: TextStyle(fontSize: 44)),
                  ),
                ),
            ]),
            const SizedBox(height: 16),
            // Score
            AnimatedBuilder(
              animation: _scoreAnim,
              builder: (_, __) => Text(
                '${_scoreAnim.value}',
                style: const TextStyle(
                    fontSize: 72, fontWeight: FontWeight.w900, color: Colors.white),
              ),
            ),
            Text('/ ${widget.total} 問正解',
                style: const TextStyle(fontSize: 16, color: Color(0xFF64748B))),
            const SizedBox(height: 12),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: pct,
                backgroundColor: const Color(0xFF1E293B),
                valueColor: const AlwaysStoppedAnimation(_kAccent),
                minHeight: 10,
              ),
            ),
            const SizedBox(height: 8),
            Text('${(pct * 100).round()}%',
                style: const TextStyle(
                    color: _kAccent, fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 12),
            Text(grade,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 4),
            Text(sub,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
            const SizedBox(height: 20),
            // Stats card
            Container(
              decoration: BoxDecoration(
                color: _kPanel,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('今回の記録',
                      style: TextStyle(
                          fontSize: 11, color: Color(0xFF475569),
                          letterSpacing: 0.08)),
                  const SizedBox(height: 8),
                  _StatRow('平均回答時間（全体）', '${avgAll.toStringAsFixed(1)}秒'),
                  if (avgCorr != null)
                    _StatRow('正解の平均時間', '${avgCorr.toStringAsFixed(1)}秒'),
                  const SizedBox(height: 4),
                  const Text('3問以上正解すると制限時間が自動調整されます',
                      style: TextStyle(fontSize: 11, color: Color(0xFF6366F1))),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) =>
                        QuizScreen(params: widget.params, settings: widget.settings))),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('🔥 リベンジ！',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (_) => false),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF334155)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('ホームに戻る',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 15)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String key_, val;
  const _StatRow(this.key_, this.val);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(key_, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          Text(val, style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    );
  }
}
