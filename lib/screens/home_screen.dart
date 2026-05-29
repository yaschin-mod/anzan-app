import 'package:flutter/material.dart';
import '../problem.dart';
import '../settings.dart';
import 'quiz_screen.dart';
import 'settings_screen.dart';

const _kDark    = Color(0xFF0A0E1A);
const _kPanel   = Color(0xFF111827);
const _kCard    = Color(0xFF1E293B);
const _kAccent  = Color(0xFF6366F1);
const _kLv1     = Color(0xFF22C55E);
const _kLv2     = Color(0xFFF59E0B);
const _kLv3     = Color(0xFFEF4444);
const _kRandom  = Color(0xFFA855F7);

class QuizParams {
  final String mode; // 'level' | 'theme' | 'random'
  final int? level;
  final String? categoryId;
  const QuizParams({required this.mode, this.level, this.categoryId});
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kDark,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        title: const Text('⚡ 暗算',
            style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white70),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              const Text('さあ、挑戦しよう！',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
              const SizedBox(height: 24),
              _ModeCard(
                icon: '📚', title: 'レベル別',
                desc: 'レベルを選んでどこまで正解できるか挑戦！',
                glowColor: _kAccent,
                onTap: () => _showLevelSelect(context, mode: 'level'),
              ),
              const SizedBox(height: 12),
              _ModeCard(
                icon: '🎯', title: 'テーマ別',
                desc: 'テーマを絞って完全制覇を目指せ！',
                glowColor: const Color(0xFF06B6D4),
                onTap: () => _showThemeSelect(context),
              ),
              const SizedBox(height: 12),
              _ModeCard(
                icon: '🎲', title: 'ランダム',
                desc: '何が来るかわからない究極のチャレンジ！',
                glowColor: _kRandom,
                onTap: () => _startQuiz(context,
                    const QuizParams(mode: 'random')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLevelSelect(BuildContext context, {required String mode, String? categoryId}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _kPanel,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('どのレベルに挑む？',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: _LevelCard(level: 1, onTap: () {
                Navigator.pop(context);
                _startQuiz(context, QuizParams(mode: mode, level: 1, categoryId: categoryId));
              })),
              const SizedBox(width: 10),
              Expanded(child: _LevelCard(level: 2, onTap: () {
                Navigator.pop(context);
                _startQuiz(context, QuizParams(mode: mode, level: 2, categoryId: categoryId));
              })),
              const SizedBox(width: 10),
              Expanded(child: _LevelCard(level: 3, onTap: () {
                Navigator.pop(context);
                _startQuiz(context, QuizParams(mode: mode, level: 3, categoryId: categoryId));
              })),
            ]),
            const SizedBox(height: 12),
            _RandomLevelCard(onTap: () {
              Navigator.pop(context);
              _startQuiz(context, QuizParams(mode: mode, level: null, categoryId: categoryId));
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showThemeSelect(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _kPanel,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (_, ctrl) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 16),
              const Text('どのテーマで戦う？',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  controller: ctrl,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final cat = categories[i];
                    return _ThemeCard(
                      icon: cat.icon,
                      label: cat.label,
                      onTap: () {
                        Navigator.pop(context);
                        _showLevelSelect(context,
                            mode: 'theme', categoryId: cat.id);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _startQuiz(BuildContext context, QuizParams params) async {
    final settings = await Settings.load();
    if (!context.mounted) return;
    Navigator.push(context,
        MaterialPageRoute(builder: (_) =>
            QuizScreen(params: params, settings: settings)));
  }
}

// ── ModeCard ─────────────────────────────────────────────────────────────────

class _ModeCard extends StatelessWidget {
  final String icon, title, desc;
  final Color glowColor;
  final VoidCallback onTap;
  const _ModeCard({
    required this.icon, required this.title, required this.desc,
    required this.glowColor, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_kCard, const Color(0xFF0F172A)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 4),
              Text(desc, style: const TextStyle(
                  fontSize: 13, color: Color(0xFF64748B))),
            ],
          )),
          const Icon(Icons.chevron_right, color: Color(0xFF475569)),
        ]),
      ),
    );
  }
}

// ── LevelCard ────────────────────────────────────────────────────────────────

class _LevelCard extends StatelessWidget {
  final int level;
  final VoidCallback onTap;
  const _LevelCard({required this.level, required this.onTap});

  static const _colors = {
    1: [Color(0xFF166534), Color(0xFF22C55E)],
    2: [Color(0xFF92400E), Color(0xFFF59E0B)],
    3: [Color(0xFF991B1B), Color(0xFFEF4444)],
  };
  static const _names = {1: '易しい', 2: '普通', 3: '難しい'};

  @override
  Widget build(BuildContext context) {
    final colors = _colors[level]!;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(children: [
          Text('Lv.$level',
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 4),
          Text(_names[level]!,
              style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ]),
      ),
    );
  }
}

class _RandomLevelCard extends StatelessWidget {
  final VoidCallback onTap;
  const _RandomLevelCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF5B21B6), Color(0xFFA855F7)],
              begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🎲', style: TextStyle(fontSize: 20)),
            SizedBox(width: 8),
            Text('レベルランダム',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

// ── ThemeCard ────────────────────────────────────────────────────────────────

class _ThemeCard extends StatelessWidget {
  final String icon, label;
  final VoidCallback onTap;
  const _ThemeCard({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF1E293B)),
        ),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
          const Spacer(),
          const Icon(Icons.chevron_right, color: Color(0xFF475569)),
        ]),
      ),
    );
  }
}
