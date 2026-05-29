import 'dart:math';

final _rand = Random();

int _ri(int min, int max) => _rand.nextInt(max - min + 1) + min;
double _rd() => _rand.nextDouble();
T _pick<T>(List<T> list) => list[_rand.nextInt(list.length)];
int _rr(int start, int stop, [int step = 1]) {
  final count = (stop - start) ~/ step;
  return start + _rand.nextInt(count) * step;
}

int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

typedef _Gen = Problem? Function();

Problem _guard(_Gen fn) {
  for (int i = 0; i < 100; i++) {
    final r = fn();
    if (r != null) return r;
  }
  return fn()!;
}

// ── カテゴリ定義 ─────────────────────────────────────────────────────────────

class Category {
  final String id;
  final String label;
  final String icon;
  const Category(this.id, this.label, this.icon);
}

const categories = [
  Category('arithmetic', '四則演算',    '🔢'),
  Category('angle',      '角度',        '📐'),
  Category('area',       '面積・辺',    '🔷'),
  Category('figure',     '図形チャレンジ', '🔵'),
  Category('fraction',   '分数・小数',  '➗'),
  Category('speed',      '速さ',        '🚀'),
  Category('sequence',   '数列',        '📊'),
  Category('tsurukame',  '鶴亀算',      '🐢'),
];

// ── Problem クラス ────────────────────────────────────────────────────────────

class Problem {
  final String question;
  final dynamic answer;
  final String hint;
  final String explanation;
  final String answerType; // 'integer' | 'fraction'
  final String category;
  final String categoryLabel;
  final int level;

  const Problem({
    required this.question,
    required this.answer,
    required this.hint,
    required this.explanation,
    required this.answerType,
    required this.category,
    required this.categoryLabel,
    required this.level,
  });

  bool checkAnswer(String input) {
    final s = input.trim();
    if (s.isEmpty) return false;
    try {
      if (answerType == 'fraction') {
        final parts = s.split('/');
        if (parts.length != 2) return false;
        final n = int.parse(parts[0].trim());
        final d = int.parse(parts[1].trim());
        if (d == 0) return false;
        final g = _gcd(n.abs(), d.abs());
        final exp = answer as List<int>;
        return (n ~/ g == exp[0]) && (d ~/ g == exp[1]);
      } else {
        final submitted = double.parse(s);
        return (submitted - (answer as num).toDouble()).abs() < 0.01;
      }
    } catch (_) {
      return false;
    }
  }

  String get correctAnswerDisplay {
    if (answerType == 'fraction') {
      final f = answer as List<int>;
      return '${f[0]}/${f[1]}';
    }
    final n = answer as num;
    if (n == n.truncateToDouble()) return n.truncate().toString();
    return n.toString();
  }
}

// ── ジェネレーター取得 ────────────────────────────────────────────────────────

Problem generateProblem(String categoryId, int level) {
  final gens = _levelGens[level]?[categoryId] ?? _levelGens[2]![categoryId]!;
  return _guard(() => _pick(gens)());
}

Problem generateRandom() {
  final cat = _pick(categories);
  final lv = _ri(1, 3);
  return generateProblem(cat.id, lv);
}

// ── レベル別ジェネレーター登録 ────────────────────────────────────────────────

final _levelGens = <int, Map<String, List<_Gen>>>{
  1: {
    'arithmetic': [_addL1, _subL1, _mulL1, _divL1],
    'angle':      [_triAngle],
    'area':       [_rectArea],
    'figure':     [_circleArea, _circleCircum],
    'fraction':   [_decimalL1],
    'speed':      [_speedL1],
    'sequence':   [_seqL1],
    'tsurukame':  [_tsurukameL1],
  },
  2: {
    'arithmetic': [_addL2, _subL2, _mulL2, _divL2],
    'angle':      [_triAngle, _parallelAngle],
    'area':       [_rectArea, _triArea, _trapArea],
    'figure':     [_circleArea, _circleCircum, _sectorArea, _sectorArc, _extAngle, _ringArea],
    'fraction':   [_fracAdd, _decimalMul],
    'speed':      [_speedL2],
    'sequence':   [_seqL2],
    'tsurukame':  [_tsurukame],
  },
  3: {
    'arithmetic': [_addL2, _subL2, _mulL2, _divL2, _addL3, _subL3],
    'angle':      [_parallelAngle, _polygonAngle],
    'area':       [_triArea, _trapArea, _pythagoras],
    'figure':     [_sectorArea, _sectorArc, _ringArea, _extAngle, _inscribedAngle, _starAngle, _similarArea, _foldAngle],
    'fraction':   [_fracAdd, _fracSub, _decimalMul],
    'speed':      [_speedL3],
    'sequence':   [_seqL3],
    'tsurukame':  [_tsurukame],
  },
};

// ═══════════════════════════════════════════════════════════════════════════════
// 四則演算
// ═══════════════════════════════════════════════════════════════════════════════

Problem? _addL1() {
  int a = _ri(11, 59), b = _ri(11, 59);
  if (a % 10 == 0 || b % 10 == 0 || (a + b) % 10 == 0) return null;
  return Problem(
    question: '$a + $b = ?',
    answer: a + b,
    hint: '足し算で計算しよう',
    explanation: '$a + $b = ${a + b}',
    answerType: 'integer',
    category: 'arithmetic', categoryLabel: '四則演算', level: 1,
  );
}

Problem? _subL1() {
  int a = _ri(20, 79), b = _ri(5, 40);
  if (b >= a - 4 || a % 10 == 0 || b % 10 == 0 || (a - b) % 10 == 0) return null;
  return Problem(
    question: '$a − $b = ?',
    answer: a - b,
    hint: '引き算で計算しよう',
    explanation: '$a − $b = ${a - b}',
    answerType: 'integer',
    category: 'arithmetic', categoryLabel: '四則演算', level: 1,
  );
}

Problem? _mulL1() {
  int a = _ri(2, 9), b = _ri(2, 9);
  return Problem(
    question: '$a × $b = ?',
    answer: a * b,
    hint: '九九で計算しよう',
    explanation: '$a × $b = ${a * b}',
    answerType: 'integer',
    category: 'arithmetic', categoryLabel: '四則演算', level: 1,
  );
}

Problem? _divL1() {
  int b = _ri(2, 9), q = _ri(2, 9);
  return Problem(
    question: '${b * q} ÷ $b = ?',
    answer: q,
    hint: '九九の逆で考えよう',
    explanation: '${b * q} ÷ $b = $q',
    answerType: 'integer',
    category: 'arithmetic', categoryLabel: '四則演算', level: 1,
  );
}

Problem? _addL2() {
  int a = _ri(27, 89), b = _ri(13, 79);
  if (a + b <= 100 || a % 10 == 0 || b % 10 == 0 || (a + b) % 10 == 0) return null;
  return Problem(
    question: '$a + $b = ?',
    answer: a + b,
    hint: '繰り上がりに注意',
    explanation: '$a + $b = ${a + b}',
    answerType: 'integer',
    category: 'arithmetic', categoryLabel: '四則演算', level: 2,
  );
}

Problem? _subL2() {
  int a = _ri(102, 500), b = _ri(25, 200);
  if (b >= a - 50 || a % 10 == 0 || b % 10 == 0 || (a - b) % 10 == 0) return null;
  return Problem(
    question: '$a − $b = ?',
    answer: a - b,
    hint: '繰り下がりに注意',
    explanation: '$a − $b = ${a - b}',
    answerType: 'integer',
    category: 'arithmetic', categoryLabel: '四則演算', level: 2,
  );
}

Problem? _mulL2() {
  int a, b;
  if (_rd() < 0.5) {
    a = _ri(12, 25); b = _ri(11, 19);
  } else {
    a = _ri(13, 29); b = _ri(6, 9);
  }
  if (a % 10 == 0 || b % 10 == 0 || (a * b) % 10 == 0) return null;
  return Problem(
    question: '$a × $b = ?',
    answer: a * b,
    hint: '分配法則を使うと楽',
    explanation: '$a × $b = ${a * b}',
    answerType: 'integer',
    category: 'arithmetic', categoryLabel: '四則演算', level: 2,
  );
}

Problem? _divL2() {
  int d = _ri(6, 15), q = _ri(7, 25);
  return Problem(
    question: '${d * q} ÷ $d = ?',
    answer: q,
    hint: '何倍になるか考えよう',
    explanation: '${d * q} ÷ $d = $q',
    answerType: 'integer',
    category: 'arithmetic', categoryLabel: '四則演算', level: 2,
  );
}

Problem? _addL3() {
  int a = _ri(100, 499), b = _ri(50, 299), c = _ri(30, 199);
  if ((a + b + c) % 10 == 0 || a % 10 == 0 || b % 10 == 0 || c % 10 == 0) return null;
  return Problem(
    question: '$a + $b + $c = ?',
    answer: a + b + c,
    hint: '3つの数を順番に足そう',
    explanation: '$a + $b + $c = ${a + b + c}',
    answerType: 'integer',
    category: 'arithmetic', categoryLabel: '四則演算', level: 3,
  );
}

Problem? _subL3() {
  int a = _ri(500, 999), b = _ri(100, 400);
  if (b >= a - 200 || a % 10 == 0 || b % 10 == 0 || (a - b) % 10 == 0) return null;
  return Problem(
    question: '$a − $b = ?',
    answer: a - b,
    hint: '繰り下がりに注意して計算しよう',
    explanation: '$a − $b = ${a - b}',
    answerType: 'integer',
    category: 'arithmetic', categoryLabel: '四則演算', level: 3,
  );
}

// ═══════════════════════════════════════════════════════════════════════════════
// 角度
// ═══════════════════════════════════════════════════════════════════════════════

Problem? _triAngle() {
  int a1 = _rr(35, 76, 5), a2 = _rr(40, 81, 5);
  int ans = 180 - a1 - a2;
  if (ans <= 0 || ans == 90 || ans % 5 != 0) return null;
  return Problem(
    question: '三角形の内角が $a1° と $a2° のとき、\n残りの角度は？',
    answer: ans,
    hint: '三角形の内角の和 = 180°',
    explanation: '180° − $a1° − $a2° = $ans°',
    answerType: 'integer',
    category: 'angle', categoryLabel: '角度', level: 1,
  );
}

Problem? _parallelAngle() {
  int angle = _rr(35, 76, 5);
  bool askSupp = _rd() < 0.5;
  int ans = askSupp ? 180 - angle : angle;
  String rel = askSupp ? '補角（同側内角）' : '錯角または同位角';
  return Problem(
    question: '平行線に交わる直線で、\n一方の角が $angle° のとき「?」は何度？',
    answer: ans,
    hint: '平行線と錯角・同位角の関係を使おう',
    explanation: '$rel なので $ans°',
    answerType: 'integer',
    category: 'angle', categoryLabel: '角度', level: 2,
  );
}

Problem? _polygonAngle() {
  int n = _pick([5, 6]);
  int total = (n - 2) * 180;
  List<int> given = List.generate(n - 1, (_) => _rr(100, 141, 5));
  int ans = total - given.reduce((a, b) => a + b);
  if (ans <= 60 || ans >= 175 || ans % 5 != 0) return null;
  String name = n == 5 ? '五角形' : '六角形';
  String givenStr = given.map((a) => '$a°').join('、');
  return Problem(
    question: '$name の残りの角度は？\n（他の角: $givenStr）',
    answer: ans,
    hint: '$name の内角の和 = $total°',
    explanation: '$total° − (${given.join(' + ')}) = $ans°',
    answerType: 'integer',
    category: 'angle', categoryLabel: '角度', level: 3,
  );
}

// ═══════════════════════════════════════════════════════════════════════════════
// 面積・辺
// ═══════════════════════════════════════════════════════════════════════════════

Problem? _rectArea() {
  int w = _ri(12, 35), h = _ri(8, 25);
  int area = w * h;
  if (w % 10 == 0 || h % 10 == 0 || area % 10 == 0 || area > 800) return null;
  return Problem(
    question: '縦 $h cm、横 $w cm の長方形の面積は？',
    answer: area,
    hint: '面積 = 縦 × 横',
    explanation: '$w × $h = $area cm²',
    answerType: 'integer',
    category: 'area', categoryLabel: '面積・辺', level: 1,
  );
}

Problem? _triArea() {
  int b = _ri(12, 30), h = _ri(8, 20);
  if ((b * h) % 2 != 0 || b % 10 == 0 || h % 10 == 0) return null;
  int area = b * h ~/ 2;
  return Problem(
    question: '底辺 $b cm、高さ $h cm の三角形の面積は？',
    answer: area,
    hint: '面積 = 底辺 × 高さ ÷ 2',
    explanation: '$b × $h ÷ 2 = $area cm²',
    answerType: 'integer',
    category: 'area', categoryLabel: '面積・辺', level: 2,
  );
}

Problem? _trapArea() {
  int top = _ri(6, 15), bot = _ri(top + 4, 28), h = _ri(6, 14);
  if ((top + bot) * h % 2 != 0) return null;
  int area = (top + bot) * h ~/ 2;
  return Problem(
    question: '上底 $top cm、下底 $bot cm、\n高さ $h cm の台形の面積は？',
    answer: area,
    hint: '面積 = (上底 + 下底) × 高さ ÷ 2',
    explanation: '($top + $bot) × $h ÷ 2 = $area cm²',
    answerType: 'integer',
    category: 'area', categoryLabel: '面積・辺', level: 2,
  );
}

const _pythagorean = [
  [3,4,5],[5,12,13],[8,15,17],[7,24,25],
  [6,8,10],[9,12,15],[12,16,20],[10,24,26],
];

Problem? _pythagoras() {
  final triple = _pick(_pythagorean);
  int a = triple[0], b = triple[1], c = triple[2];
  bool askC = _rd() < 0.7;
  if (askC) {
    return Problem(
      question: '直角三角形の2辺が $a cm と $b cm のとき、\n斜辺の長さは何 cm？',
      answer: c,
      hint: 'ピタゴラスの定理: a² + b² = c²',
      explanation: '√($a² + $b²) = √${a*a+b*b} = $c cm',
      answerType: 'integer',
      category: 'area', categoryLabel: '面積・辺', level: 3,
    );
  } else {
    return Problem(
      question: '直角三角形の斜辺が $c cm、\n一辺が $b cm のとき、\nもう一辺の長さは何 cm？',
      answer: a,
      hint: 'ピタゴラスの定理: a² = c² − b²',
      explanation: '√($c² − $b²) = √${c*c-b*b} = $a cm',
      answerType: 'integer',
      category: 'area', categoryLabel: '面積・辺', level: 3,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// 図形チャレンジ
// ═══════════════════════════════════════════════════════════════════════════════

Problem? _circleArea() {
  int r = _pick([2, 3, 4, 5, 6, 7, 8, 10]);
  return Problem(
    question: '半径 $r cm の円の面積は何π cm² ですか？\n（πの係数を整数で答えよ）',
    answer: r * r,
    hint: '円の面積 = 半径 × 半径 × π',
    explanation: 'π × $r² = ${r * r}π cm²',
    answerType: 'integer',
    category: 'figure', categoryLabel: '図形チャレンジ', level: 1,
  );
}

Problem? _circleCircum() {
  int r = _pick([2, 3, 4, 5, 6, 7, 8, 9, 10]);
  return Problem(
    question: '半径 $r cm の円の周の長さは何π cm ですか？\n（πの係数を整数で答えよ）',
    answer: 2 * r,
    hint: '円の周の長さ = 2 × 半径 × π',
    explanation: '2 × $r × π = ${2 * r}π cm',
    answerType: 'integer',
    category: 'figure', categoryLabel: '図形チャレンジ', level: 1,
  );
}

// おうぎ形: [r, angle, areaCoeff]
const _sectorAreaData = [
  [4,90,4],[6,90,9],[8,90,16],[10,90,25],
  [3,120,3],[6,120,12],[9,120,27],
  [6,60,6],[4,180,8],[6,180,18],
  [4,270,12],[4,45,2],[8,45,8],[12,30,12],
  [6,150,15],[4,135,6],
];

Problem? _sectorArea() {
  final d = _pick(_sectorAreaData);
  int r = d[0], angle = d[1], coeff = d[2];
  return Problem(
    question: '半径 $r cm、中心角 $angle° のおうぎ形の面積は\n何π cm² ですか？（係数を答えよ）',
    answer: coeff,
    hint: 'おうぎ形の面積 = 半径² × π × 中心角 ÷ 360',
    explanation: '$r² × π × $angle ÷ 360 = ${coeff}π cm²',
    answerType: 'integer',
    category: 'figure', categoryLabel: '図形チャレンジ', level: 2,
  );
}

// 弧の長さ: [r, angle, arcCoeff]
const _sectorArcData = [
  [3,60,1],[6,60,2],[9,60,3],
  [4,90,2],[6,90,3],[8,90,4],[10,90,5],
  [3,120,2],[6,120,4],[9,120,6],
  [5,72,2],[5,144,4],
  [3,180,3],[5,180,5],[6,180,6],
  [6,240,8],[3,240,4],
];

Problem? _sectorArc() {
  final d = _pick(_sectorArcData);
  int r = d[0], angle = d[1], coeff = d[2];
  return Problem(
    question: '半径 $r cm、中心角 $angle° のおうぎ形の弧の長さは\n何π cm ですか？（係数を答えよ）',
    answer: coeff,
    hint: '弧の長さ = 2 × 半径 × π × 中心角 ÷ 360',
    explanation: '2 × $r × π × $angle ÷ 360 = ${coeff}π cm',
    answerType: 'integer',
    category: 'figure', categoryLabel: '図形チャレンジ', level: 2,
  );
}

Problem? _extAngle() {
  int a1 = _rr(25, 76, 5), a2 = _rr(25, 76, 5);
  if (a1 + a2 >= 175) return null;
  return Problem(
    question: '三角形の外角定理：\n内角 $a1° と $a2° の、隣り合わない\n外角は何度ですか？',
    answer: a1 + a2,
    hint: '外角 = 隣り合わない2つの内角の和',
    explanation: '$a1° + $a2° = ${a1 + a2}°',
    answerType: 'integer',
    category: 'figure', categoryLabel: '図形チャレンジ', level: 2,
  );
}

Problem? _ringArea() {
  int R = _ri(4, 12), r = _ri(1, 5);
  if (r >= R - 1) return null;
  int coeff = R * R - r * r;
  return Problem(
    question: '外側の半径 $R cm、内側の半径 $r cm の\nドーナツ形の面積は何π cm² ですか？',
    answer: coeff,
    hint: '大きい円 − 小さい円',
    explanation: '($R² − $r²)π = ${coeff}π cm²',
    answerType: 'integer',
    category: 'figure', categoryLabel: '図形チャレンジ', level: 2,
  );
}

Problem? _inscribedAngle() {
  if (_rd() < 0.5) {
    int ca = _rr(40, 161, 10);
    return Problem(
      question: '円の中心角が $ca° のとき、\n同じ弧に対する円周角は何度ですか？',
      answer: ca ~/ 2,
      hint: '円周角 = 中心角 ÷ 2',
      explanation: '$ca° ÷ 2 = ${ca ~/ 2}°',
      answerType: 'integer',
      category: 'figure', categoryLabel: '図形チャレンジ', level: 3,
    );
  } else {
    int ins = _rr(20, 81, 10);
    return Problem(
      question: '円周角が $ins° のとき、\n同じ弧に対する中心角は何度ですか？',
      answer: ins * 2,
      hint: '中心角 = 円周角 × 2',
      explanation: '$ins° × 2 = ${ins * 2}°',
      answerType: 'integer',
      category: 'figure', categoryLabel: '図形チャレンジ', level: 3,
    );
  }
}

Problem? _starAngle() {
  return const Problem(
    question: '五芒星（☆）の先端5つの角度の\n合計は何度ですか？',
    answer: 180,
    hint: '三角形の外角と内角の関係を使おう',
    explanation: '五芒星の先端5角の和は、\n三角形1つ分の内角の和に等しい = 180°',
    answerType: 'integer',
    category: 'figure', categoryLabel: '図形チャレンジ', level: 3,
  );
}

Problem? _similarArea() {
  const pairs = [
    [1,2,1,4],[1,3,1,9],[1,4,1,16],
    [2,3,4,9],[2,5,4,25],[3,4,9,16],[3,5,9,25],
  ];
  final p = _pick(pairs);
  int m = p[0], n = p[1], am = p[2], an = p[3];
  int k = _ri(2, 8);
  int small = am * k, large = an * k;
  if (_rd() < 0.5) {
    return Problem(
      question: '相似比 $m:$n の2つの三角形で、\n小さい方の面積が $small cm² のとき、\n大きい方の面積は何 cm² ですか？',
      answer: large,
      hint: '面積比 = 相似比の2乗 → $m²:$n² = $am:$an',
      explanation: '面積比 $am:$an\n$small × $an ÷ $am = $large cm²',
      answerType: 'integer',
      category: 'figure', categoryLabel: '図形チャレンジ', level: 3,
    );
  } else {
    return Problem(
      question: '相似比 $m:$n の2つの三角形で、\n大きい方の面積が $large cm² のとき、\n小さい方の面積は何 cm² ですか？',
      answer: small,
      hint: '面積比 = 相似比の2乗 → $m²:$n² = $am:$an',
      explanation: '面積比 $am:$an\n$large × $am ÷ $an = $small cm²',
      answerType: 'integer',
      category: 'figure', categoryLabel: '図形チャレンジ', level: 3,
    );
  }
}

Problem? _foldAngle() {
  int theta = _rr(25, 76, 5);
  int ans = 180 - 2 * theta;
  if (ans <= 0) return null;
  return Problem(
    question: '紙テープを折り曲げたとき、\n折り目と紙のなす角が $theta° でした。\n折り曲げた部分の先端の角度 x は何度？',
    answer: ans,
    hint: '折り返した三角形は二等辺三角形！',
    explanation: '底角はどちらも $theta°\nx = 180° − $theta° − $theta° = $ans°',
    answerType: 'integer',
    category: 'figure', categoryLabel: '図形チャレンジ', level: 3,
  );
}

// ═══════════════════════════════════════════════════════════════════════════════
// 分数・小数
// ═══════════════════════════════════════════════════════════════════════════════

Problem? _decimalL1() {
  int b = _pick([2, 4, 6, 8, 10, 12, 14, 16, 18, 20]);
  return Problem(
    question: '0.5 × $b = ?',
    answer: b ~/ 2,
    hint: '0.5 = 1/2 なので ÷2 と同じ',
    explanation: '0.5 × $b = $b ÷ 2 = ${b ~/ 2}',
    answerType: 'integer',
    category: 'fraction', categoryLabel: '分数・小数', level: 1,
  );
}

const _denoms = [3, 4, 5, 6, 8, 9, 10, 12];

Problem? _fracAdd() {
  int d1 = _pick(_denoms), d2 = _pick(_denoms);
  if (d1 == d2) return null;
  int g = _gcd(d1, d2);
  int lcd = d1 * d2 ~/ g;
  if (lcd > 60) return null;
  int n1 = _ri(1, d1 - 1), n2 = _ri(1, d2 - 1);
  int num = n1 * (lcd ~/ d1) + n2 * (lcd ~/ d2);
  int fg = _gcd(num, lcd);
  int rn = num ~/ fg, rd = lcd ~/ fg;
  if (rn == rd || num % lcd == 0) return null;
  return Problem(
    question: '$n1/$d1 + $n2/$d2 = ?（既約分数で）',
    answer: [rn, rd],
    hint: '通分して足し算',
    explanation: '$n1/$d1 + $n2/$d2 = $rn/$rd',
    answerType: 'fraction',
    category: 'fraction', categoryLabel: '分数・小数', level: 2,
  );
}

Problem? _fracSub() {
  int d1 = _pick(_denoms), d2 = _pick(_denoms);
  if (d1 == d2) return null;
  int g = _gcd(d1, d2);
  int lcd = d1 * d2 ~/ g;
  if (lcd > 60) return null;
  int n1 = _ri(1, d1 - 1), n2 = _ri(1, d2 - 1);
  int v1 = n1 * (lcd ~/ d1), v2 = n2 * (lcd ~/ d2);
  if (v1 <= v2) return null;
  int num = v1 - v2;
  int fg = _gcd(num, lcd);
  int rn = num ~/ fg, rd = lcd ~/ fg;
  if (num == 0) return null;
  return Problem(
    question: '$n1/$d1 − $n2/$d2 = ?（既約分数で）',
    answer: [rn, rd],
    hint: '通分して引き算',
    explanation: '$n1/$d1 − $n2/$d2 = $rn/$rd',
    answerType: 'fraction',
    category: 'fraction', categoryLabel: '分数・小数', level: 3,
  );
}

const _decPairs = [
  [15, 2], [25, 4], [15, 6], [25, 8],
  [35, 2], [35, 4], [15, 8], [25, 12],
];

Problem? _decimalMul() {
  final pair = _pick(_decPairs);
  double a = pair[0] / 10.0;
  int b = pair[1];
  double ans = a * b;
  int ansInt = ans.round();
  return Problem(
    question: '$a × $b = ?',
    answer: ansInt,
    hint: '小数を分数に直すと計算しやすい',
    explanation: '$a × $b = $ansInt',
    answerType: 'integer',
    category: 'fraction', categoryLabel: '分数・小数', level: 2,
  );
}

// ═══════════════════════════════════════════════════════════════════════════════
// 速さ
// ═══════════════════════════════════════════════════════════════════════════════

Problem? _speedL1() {
  int v = _pick([40, 50, 60, 80]), t = _ri(2, 4);
  return Problem(
    question: '時速 $v km で $t 時間走ると\n何 km 進みますか？',
    answer: v * t,
    hint: '距離 = 速さ × 時間',
    explanation: '$v × $t = ${v * t} km',
    answerType: 'integer',
    category: 'speed', categoryLabel: '速さ', level: 1,
  );
}

Problem? _speedL2() {
  int type = _ri(0, 2);
  if (type == 0) {
    int v = _pick([40, 50, 60, 70, 80]), t = _ri(2, 6);
    return Problem(
      question: '時速 $v km で $t 時間走ると\n何 km 進みますか？',
      answer: v * t,
      hint: '距離 = 速さ × 時間',
      explanation: '$v × $t = ${v * t} km',
      answerType: 'integer',
      category: 'speed', categoryLabel: '速さ', level: 2,
    );
  } else if (type == 1) {
    int v = _pick([30, 40, 50, 60, 80]), k = _ri(2, 5);
    return Problem(
      question: '${v * k} km を時速 $v km で走ると\n何時間かかりますか？',
      answer: k,
      hint: '時間 = 距離 ÷ 速さ',
      explanation: '${v * k} ÷ $v = $k 時間',
      answerType: 'integer',
      category: 'speed', categoryLabel: '速さ', level: 2,
    );
  } else {
    int t = _ri(2, 5), v = _pick([30, 40, 50, 60, 70, 80]);
    return Problem(
      question: '${v * t} km を $t 時間で走ると\n時速何 km ですか？',
      answer: v,
      hint: '速さ = 距離 ÷ 時間',
      explanation: '${v * t} ÷ $t = $v km/h',
      answerType: 'integer',
      category: 'speed', categoryLabel: '速さ', level: 2,
    );
  }
}

Problem? _speedL3() {
  int v = _pick([60, 70, 80, 90, 100, 120]), t = _ri(3, 10);
  return Problem(
    question: '分速 $v m で $t 分歩くと\n何 m 進みますか？',
    answer: v * t,
    hint: '距離 = 速さ × 時間',
    explanation: '$v × $t = ${v * t} m',
    answerType: 'integer',
    category: 'speed', categoryLabel: '速さ', level: 3,
  );
}

// ═══════════════════════════════════════════════════════════════════════════════
// 数列
// ═══════════════════════════════════════════════════════════════════════════════

Problem? _seqL1() {
  int a1 = _ri(2, 15), d = _ri(2, 7);
  List<int> terms = List.generate(4, (i) => a1 + d * i);
  int ans = a1 + d * 4;
  return Problem(
    question: '数列の次の項は？\n${terms.join('、')}、?',
    answer: ans,
    hint: '隣の差（公差）を求めよう',
    explanation: '公差 $d、よって ${terms.last} + $d = $ans',
    answerType: 'integer',
    category: 'sequence', categoryLabel: '数列', level: 1,
  );
}

Problem? _seqL2() {
  if (_rd() < 0.5) {
    int a1 = _ri(3, 25), d = _ri(3, 15);
    List<int> terms = List.generate(5, (i) => a1 + d * i);
    int ans = a1 + d * 5;
    return Problem(
      question: '数列の次の項は？\n${terms.join('、')}、?',
      answer: ans,
      hint: '公差を求めよう',
      explanation: '公差 $d、よって ${terms.last} + $d = $ans',
      answerType: 'integer',
      category: 'sequence', categoryLabel: '数列', level: 2,
    );
  } else {
    int a1 = _ri(2, 20), d = _ri(4, 12), n = _ri(8, 15);
    int ans = a1 + (n - 1) * d;
    return Problem(
      question: '初項 $a1、公差 $d の等差数列の\n第 $n 項は？',
      answer: ans,
      hint: '第n項 = 初項 + (n−1) × 公差',
      explanation: '$a1 + ($n−1) × $d = $ans',
      answerType: 'integer',
      category: 'sequence', categoryLabel: '数列', level: 2,
    );
  }
}

Problem? _seqL3() {
  if (_rd() < 0.5) {
    int a1 = _ri(2, 20), d = _ri(4, 12), n = _ri(10, 20);
    int ans = a1 + (n - 1) * d;
    return Problem(
      question: '初項 $a1、公差 $d の等差数列の\n第 $n 項は？',
      answer: ans,
      hint: '第n項 = 初項 + (n−1) × 公差',
      explanation: '$a1 + ($n−1) × $d = $ans',
      answerType: 'integer',
      category: 'sequence', categoryLabel: '数列', level: 3,
    );
  } else {
    int r = _pick([2, 3]), a1 = _ri(2, 6);
    List<int> terms = List.generate(5, (i) => a1 * pow(r, i).toInt());
    int ans = terms.last * r;
    return Problem(
      question: '数列の次の項は？\n${terms.join('、')}、?',
      answer: ans,
      hint: '公比に注目しよう',
      explanation: '公比 $r、よって ${terms.last} × $r = $ans',
      answerType: 'integer',
      category: 'sequence', categoryLabel: '数列', level: 3,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// 鶴亀算
// ═══════════════════════════════════════════════════════════════════════════════

Problem? _tsurukameL1() {
  int nb = _ri(2, 5), na = _ri(3, 7);
  int total = na + nb, legs = 2 * na + 4 * nb;
  return Problem(
    question: '鶴と亀が合わせて $total 匹います。\n脚の合計は $legs 本です。\n鶴は何匹ですか？',
    answer: na,
    hint: '全員が鶴（2本足）だったら？',
    explanation: '2×鶴 + 4×亀 = $legs、鶴+亀=$total → 鶴=$na',
    answerType: 'integer',
    category: 'tsurukame', categoryLabel: '鶴亀算', level: 1,
  );
}

// [A名, Aの足数, B名, Bの足数, 単位, 個体カウンター]
const _tsurukameVariants = [
  ['鶴', 2, '亀', 4, '脚', '匹'],
  ['うさぎ', 4, 'ニワトリ', 2, '脚', '羽'],
  ['自転車', 2, '三輪車', 3, '輪', '台'],
];

Problem? _tsurukame() {
  final v = _pick(_tsurukameVariants);
  String na = v[0] as String, nb = v[2] as String;
  String unit = v[4] as String, counter = v[5] as String;
  int la = v[1] as int, lb = v[3] as int;
  int ca = _ri(4, 15), cb = _ri(3, 12);
  int total = ca + cb, legs = la * ca + lb * cb;
  bool askA = _rd() < 0.5;
  return Problem(
    question: '$na と $nb が合わせて $total $counter います。\n$unit の合計は $legs 本です。\n${askA ? na : nb}は何$counter ですか？',
    answer: askA ? ca : cb,
    hint: '全員が少ない方の足数だったとして考えよう',
    explanation: '${askA ? na : nb} = ${askA ? ca : cb} $counter',
    answerType: 'integer',
    category: 'tsurukame', categoryLabel: '鶴亀算', level: 2,
  );
}
