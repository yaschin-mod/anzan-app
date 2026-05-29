import 'package:flutter/material.dart';
import '../settings.dart';

const _kPanel = Color(0xFF111827);
const _kCard  = Color(0xFF1E293B);

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Settings _settings;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    Settings.load().then((s) => setState(() { _settings = s; _loaded = true; }));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: _kPanel,
        title: const Text('⚙️ 設定',
            style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
        centerTitle: true,
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionLabel('問題数'),
                    _SettingCard(child: DropdownButton<int>(
                      value: _settings.problemCount,
                      dropdownColor: _kCard,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      underline: const SizedBox(),
                      isExpanded: true,
                      items: [5, 10, 15, 20].map((v) =>
                          DropdownMenuItem(value: v, child: Text('$v 問'))).toList(),
                      onChanged: (v) => setState(() => _settings.problemCount = v!),
                    )),
                    const SizedBox(height: 20),
                    _sectionLabel('制限時間（秒）'),
                    _SettingCard(child: Column(children: [
                      _TimeLimitRow('Lv.1 易しい', const Color(0xFF22C55E),
                          _settings.timeLimit[1]!,
                          (v) => setState(() => _settings.timeLimit[1] = v)),
                      const Divider(color: Color(0xFF334155)),
                      _TimeLimitRow('Lv.2 普通', const Color(0xFFF59E0B),
                          _settings.timeLimit[2]!,
                          (v) => setState(() => _settings.timeLimit[2] = v)),
                      const Divider(color: Color(0xFF334155)),
                      _TimeLimitRow('Lv.3 難しい', const Color(0xFFEF4444),
                          _settings.timeLimit[3]!,
                          (v) => setState(() => _settings.timeLimit[3] = v)),
                    ])),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () async {
                        await _settings.save();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('設定を保存しました ✓'),
                              backgroundColor: Color(0xFF22C55E),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('保存する',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text.toUpperCase(),
        style: const TextStyle(
            fontSize: 11, color: Color(0xFF64748B), letterSpacing: 0.1)),
  );
}

class _SettingCard extends StatelessWidget {
  final Widget child;
  const _SettingCard({required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _kCard,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF334155)),
    ),
    child: child,
  );
}

class _TimeLimitRow extends StatelessWidget {
  final String label;
  final Color color;
  final int value;
  final ValueChanged<int> onChanged;
  const _TimeLimitRow(this.label, this.color, this.value, this.onChanged);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 14))),
        SizedBox(
          width: 70,
          child: TextFormField(
            initialValue: value.toString(),
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF334155))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF334155))),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF6366F1))),
              filled: true,
              fillColor: const Color(0xFF0F172A),
            ),
            onChanged: (v) {
              final n = int.tryParse(v);
              if (n != null && n >= 5 && n <= 300) onChanged(n);
            },
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(left: 6),
          child: Text('秒', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
        ),
      ]),
    );
  }
}
