import 'package:shared_preferences/shared_preferences.dart';

class Settings {
  int problemCount;
  Map<int, int> timeLimit;
  Map<String, int> themeTimeLimit;

  Settings({
    this.problemCount = 10,
    Map<int, int>? timeLimit,
    Map<String, int>? themeTimeLimit,
  })  : timeLimit = timeLimit ?? {1: 90, 2: 60, 3: 45},
        themeTimeLimit = themeTimeLimit ?? {};

  int getTimeLimit(String category, int level) {
    return themeTimeLimit['${category}_$level'] ?? timeLimit[level] ?? 60;
  }

  static Future<Settings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final count = prefs.getInt('problemCount') ?? 10;
    final t1 = prefs.getInt('timeLimit_1') ?? 90;
    final t2 = prefs.getInt('timeLimit_2') ?? 60;
    final t3 = prefs.getInt('timeLimit_3') ?? 45;
    return Settings(
      problemCount: count,
      timeLimit: {1: t1, 2: t2, 3: t3},
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('problemCount', problemCount);
    await prefs.setInt('timeLimit_1', timeLimit[1]!);
    await prefs.setInt('timeLimit_2', timeLimit[2]!);
    await prefs.setInt('timeLimit_3', timeLimit[3]!);
  }
}
