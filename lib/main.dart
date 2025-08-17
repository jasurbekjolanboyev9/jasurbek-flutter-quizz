import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JasurbekFlutterApp());
}

/* ================= APP SHELL ================= */

class JasurbekFlutterApp extends StatelessWidget {
  const JasurbekFlutterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Jasurbek Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme(),
      ),
      home: const SplashScreen(),
    );
  }
}

/* ================= SPLASH ================= */

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Short splash, then go to Login
    Future.delayed(const Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // 3 ta logo yonma-yon
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipOval(
                child: Image.asset('assets/flutter.png',
                    width: 80, height: 80, fit: BoxFit.cover),
              ),
              const SizedBox(width: 16),
              ClipOval(
                child: Image.asset('assets/dart.png',
                    width: 80, height: 80, fit: BoxFit.cover),
              ),
              const SizedBox(width: 16),
              ClipOval(
                child: Image.asset('assets/logo.png',
                    width: 80, height: 80, fit: BoxFit.cover),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Jasurbek Flutter',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          const CircularProgressIndicator(),
        ]),
      ),
    );
  }
}

/* ================= LOGIN (Admin) ================= */

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

// Admin credentials (simple local check)
const String adminEmail = 'Jasurbek.uz';
const String adminPassword = '40138512';

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  bool obscure = true;
  bool loading = false;

  void _login() {
    final email = emailCtrl.text.trim();
    final pass = passCtrl.text.trim();

    setState(() => loading = true);
    Future.delayed(const Duration(milliseconds: 400), () {
      setState(() => loading = false);
      if (email == adminEmail && pass == adminPassword) {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const RootPage()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Email yoki parol noto‘g‘ri'),
              backgroundColor: Colors.red),
        );
      }
    });
  }

  Future<void> _openTelegram() async {
    const url = 'https://t.me/serinaqu';
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Telegram linkini ochib bo‘lmadi'),
            backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Card(
            elevation: 12,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                // Logo in CircleAvatar
                CircleAvatar(
                  radius: 48,
                  backgroundImage: const AssetImage('assets/logo1.png'),
                ),
                const SizedBox(height: 12),
                Text('Admin Kirish',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.email), labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passCtrl,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock),
                    labelText: 'Parol',
                    suffixIcon: IconButton(
                      icon: Icon(
                          obscure ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => obscure = !obscure),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: loading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.login),
                    label: const Text('Kirish'),
                    onPressed: loading ? null : _login,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _openTelegram,
                  child: const Text(
                      'Login va parolni olish uchun adminga murojaat qiling!)'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/* ================= ROOT (Bottom nav) ================= */

class RootPage extends StatefulWidget {
  const RootPage({super.key});
  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int navIndex = 0;
  late final QuizController controller;

  @override
  void initState() {
    super.initState();
    controller = QuizController();
    controller.loadSaved();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      QuizScreen(controller: controller),
      PracticeScreen(),
      LearnScreen(),
      CreatorScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            // App logo in AppBar
            Image.asset('assets/logo.png', width: 32, height: 32),
            const SizedBox(width: 8),
            const Text('Jasurbek Flutter'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Logout -> back to login
              Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (r) => false);
            },
            tooltip: 'Chiqish',
          )
        ],
      ),
      body: pages[navIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: navIndex,
        onDestinationSelected: (i) => setState(() => navIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.quiz_outlined), label: 'Quiz'),
          NavigationDestination(
              icon: Icon(Icons.code_outlined), label: 'Practice'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_outlined), label: 'Learn'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Yaratuvchi'),
        ],
      ),
      floatingActionButton: navIndex == 0
          ? FloatingActionButton(
              child: const Icon(Icons.add),
              tooltip: "Yangi savol qo'shish",
              onPressed: () => _showAddQuestionModal(context, controller),
            )
          : null,
    );
  }

  void _showAddQuestionModal(BuildContext context, QuizController controller) {
    final qCtrl = TextEditingController();
    final a1 = TextEditingController();
    final a2 = TextEditingController();
    final a3 = TextEditingController();
    final a4 = TextEditingController();
    final correct = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Yangi savol qo\'shish',
                style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
                controller: qCtrl,
                decoration: const InputDecoration(labelText: 'Savol matni')),
            TextField(
                controller: a1,
                decoration: const InputDecoration(labelText: 'Javob 1')),
            TextField(
                controller: a2,
                decoration: const InputDecoration(labelText: 'Javob 2')),
            TextField(
                controller: a3,
                decoration: const InputDecoration(labelText: 'Javob 3')),
            TextField(
                controller: a4,
                decoration: const InputDecoration(labelText: 'Javob 4')),
            TextField(
                controller: correct,
                decoration: const InputDecoration(
                    labelText: 'To\'g\'ri javob (butun indeks: 0..3)')),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Bekor'))),
              const SizedBox(width: 8),
              Expanded(
                  child: FilledButton(
                      onPressed: () {
                        final q = qCtrl.text.trim();
                        final opts = [a1.text, a2.text, a3.text, a4.text]
                            .map((s) => s.trim())
                            .toList();
                        final idx = int.tryParse(correct.text.trim()) ?? 0;
                        if (q.isEmpty || opts.any((o) => o.isEmpty)) {
                          ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                              content: Text('Hamma maydonlarni to\'ldiring')));
                          return;
                        }
                        controller.addCustomQuestion(q, opts, idx);
                        Navigator.pop(ctx);
                      },
                      child: const Text('Qo\'shish'))),
            ]),
            const SizedBox(height: 12),
          ]),
        ),
      ),
    );
  }
}

/* ================= DATA MODELS & QUESTION BANK ================= */

enum QType { mcq, tf, fill }

enum Difficulty { beginner, intermediate, advanced }

class Question {
  final String id;
  final String category;
  final String title;
  final String prompt;
  final QType type;
  final List<String>? options;
  final int? answerIndex;
  final bool? tfAnswer;
  final List<String>? fillAnswers;
  final String explanation;
  final Difficulty difficulty;

  Question.mcq({
    required this.id,
    required this.category,
    required this.title,
    required this.prompt,
    required this.options,
    required this.answerIndex,
    required this.explanation,
    this.difficulty = Difficulty.beginner,
  })  : type = QType.mcq,
        tfAnswer = null,
        fillAnswers = null;

  Question.tf({
    required this.id,
    required this.category,
    required this.title,
    required this.prompt,
    required this.tfAnswer,
    required this.explanation,
    this.difficulty = Difficulty.beginner,
  })  : type = QType.tf,
        options = null,
        answerIndex = null,
        fillAnswers = null;

  Question.fill({
    required this.id,
    required this.category,
    required this.title,
    required this.prompt,
    required this.fillAnswers,
    required this.explanation,
    this.difficulty = Difficulty.intermediate,
  })  : type = QType.fill,
        options = null,
        answerIndex = null,
        tfAnswer = null;

  bool isCorrect(dynamic userInput) {
    switch (type) {
      case QType.mcq:
        return userInput is int && userInput == answerIndex;
      case QType.tf:
        return userInput is bool && userInput == tfAnswer;
      case QType.fill:
        if (userInput is! String) return false;
        final n = _norm(userInput);
        return fillAnswers!.any((e) => _norm(e) == n);
    }
  }

  static String _norm(String s) =>
      s.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

// A starter bank (you can expand or load from JSON later)
final List<Question> initialBank = [
  Question.mcq(
    id: 'q1',
    category: 'Dart Basics',
    title: 'O‘zgaruvchi arifmetikasi',
    prompt: 'var x = 5; x += 2; print(x); Konsolda nima chiqadi?',
    options: ['5', '7', 'Error', 'null'],
    answerIndex: 1,
    explanation: 'x=5; x+=2 -> 7.',
    difficulty: Difficulty.beginner,
  ),
  Question.tf(
    id: 'q2',
    category: 'Dart Null Safety',
    title: 'Null safety',
    prompt: 'Dart 2.12+ da null safety mavjudmi?',
    tfAnswer: true,
    explanation: 'Ha, ? belgisi bilan nullable turlar ishlaydi.',
    difficulty: Difficulty.beginner,
  ),
  Question.fill(
    id: 'q3',
    category: 'Dart Const/Final',
    title: 'Const vs final',
    prompt: '____ — compile-time constant; final — runtime bir marta assign.',
    fillAnswers: ['const'],
    explanation: 'const compile-time; final runtime.',
    difficulty: Difficulty.intermediate,
  ),
  Question.mcq(
    id: 'q4',
    category: 'Flutter Widgets',
    title: 'Stateful vs Stateless',
    prompt: 'Agar UI holati o‘zgaradi — qaysi widget?',
    options: ['StatelessWidget', 'StatefulWidget', 'Container', 'Builder'],
    answerIndex: 1,
    explanation: 'StatefulWidget holatni ushlab turadi.',
    difficulty: Difficulty.beginner,
  ),
  // add more as needed...
];

/* ================= STORAGE (SharedPreferences) ================= */

class QuizSave {
  final int idx;
  final int score;
  final Set<String> wrongIds;
  final bool completed;
  final Difficulty difficulty;
  const QuizSave(
      {required this.idx,
      required this.score,
      required this.wrongIds,
      required this.completed,
      required this.difficulty});
}

class QuizStorage {
  static const kIdx = 'idx';
  static const kScore = 'score';
  static const kWrong = 'wrong';
  static const kCompleted = 'completed';
  static const kDiff = 'difficulty';

  Future<void> save(int idx, int score, Set<String> wrong, bool completed,
      Difficulty diff) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setInt(kIdx, idx);
    await sp.setInt(kScore, score);
    await sp.setStringList(kWrong, wrong.toList());
    await sp.setBool(kCompleted, completed);
    await sp.setInt(kDiff, diff.index);
  }

  Future<QuizSave?> load() async {
    final sp = await SharedPreferences.getInstance();
    if (!sp.containsKey(kIdx)) return null;
    final idx = sp.getInt(kIdx) ?? 0;
    final score = sp.getInt(kScore) ?? 0;
    final wrong = (sp.getStringList(kWrong) ?? []).toSet();
    final completed = sp.getBool(kCompleted) ?? false;
    final diff = Difficulty.values[sp.getInt(kDiff) ?? 0];
    return QuizSave(
        idx: idx,
        score: score,
        wrongIds: wrong,
        completed: completed,
        difficulty: diff);
  }

  Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(kIdx);
    await sp.remove(kScore);
    await sp.remove(kWrong);
    await sp.remove(kCompleted);
    await sp.remove(kDiff);
  }
}

/* ================= CONTROLLER ================= */

class QuizController extends ChangeNotifier {
  final QuizStorage storage = QuizStorage();

  List<Question> source = List<Question>.from(initialBank);
  List<Question> list = [];
  int idx = 0;
  int score = 0;
  bool completed = false;
  bool showExplanation = false;
  final Set<String> wrongIds = {};
  Difficulty difficulty = Difficulty.beginner;

  // user inputs
  int? selectedMcq;
  bool? selectedTf;
  String fillInput = '';

  // Total getter for number of questions
  int get total => list.length;

  QuizController() {
    _applyDifficulty();
  }

  void _applyDifficulty() {
    list = source.where((q) => q.difficulty == difficulty).toList();
    if (list.isEmpty) list = List.from(source);
    idx = 0;
    score = 0;
    completed = false;
    showExplanation = false;
    wrongIds.clear();
    selectedMcq = null;
    selectedTf = null;
    fillInput = '';
    notifyListeners();
  }

  void setDifficulty(Difficulty d) {
    difficulty = d;
    _applyDifficulty();
  }

  bool get canSubmit {
    final q = current;
    switch (q.type) {
      case QType.mcq:
        return selectedMcq != null;
      case QType.tf:
        return selectedTf != null;
      case QType.fill:
        return fillInput.trim().isNotEmpty;
    }
  }

  Question get current => list[idx];

  void selectMcq(int i) {
    if (showExplanation) return;
    selectedMcq = i;
    notifyListeners();
  }

  void selectTf(bool v) {
    if (showExplanation) return;
    selectedTf = v;
    notifyListeners();
  }

  void setFill(String s) {
    if (showExplanation) return;
    fillInput = s;
  }

  Future<void> submit() async {
    if (!canSubmit) return;
    final ok = current.isCorrect(_userInput());
    if (ok)
      score++;
    else
      wrongIds.add(current.id);
    showExplanation = true;
    notifyListeners();
    await storage.save(idx, score, wrongIds, false, difficulty);
  }

  dynamic _userInput() {
    switch (current.type) {
      case QType.mcq:
        return selectedMcq;
      case QType.tf:
        return selectedTf;
      case QType.fill:
        return fillInput;
    }
  }

  Future<void> next() async {
    if (idx < list.length - 1) {
      idx++;
      selectedMcq = null;
      selectedTf = null;
      fillInput = '';
      showExplanation = false;
      notifyListeners();
      await storage.save(idx, score, wrongIds, false, difficulty);
    } else {
      completed = true;
      notifyListeners();
      await storage.save(idx, score, wrongIds, true, difficulty);
    }
  }

  Future<void> restart({bool clearSave = false}) async {
    _applyDifficulty();
    if (clearSave) await storage.clear();
  }

  Future<void> reviewWrong() async {
    if (wrongIds.isEmpty) return;
    list = source.where((q) => wrongIds.contains(q.id)).toList();
    idx = 0;
    score = 0;
    completed = false;
    showExplanation = false;
    notifyListeners();
  }

  Future<void> loadSaved() async {
    final s = await storage.load();
    if (s == null) return;
    difficulty = s.difficulty;
    _applyDifficulty();
    idx = s.idx.clamp(0, list.length - 1);
    score = s.score.clamp(0, list.length);
    wrongIds
      ..clear()
      ..addAll(s.wrongIds);
    completed = s.completed;
    notifyListeners();
  }

  // adding custom question
  void addCustomQuestion(
      String prompt, List<String> options, int correctIndex) {
    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    final q = Question.mcq(
      id: id,
      category: 'Custom',
      title: prompt.length > 50 ? prompt.substring(0, 50) + '...' : prompt,
      prompt: prompt,
      options: options,
      answerIndex: correctIndex,
      explanation: 'Custom question',
      difficulty: Difficulty.beginner,
    );
    source.insert(0, q);
    _applyDifficulty();
  }
}

/* ================= QUIZ UI ================= */

class QuizScreen extends StatefulWidget {
  final QuizController controller;
  const QuizScreen({super.key, required this.controller});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final fillCtrl = TextEditingController();

  @override
  void dispose() {
    fillCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: ListenableBuilder(
        listenable: c,
        builder: (_, __) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(spacing: 8, children: [
                ChoiceChip(
                    label: const Text('Beginner'),
                    selected: c.difficulty == Difficulty.beginner,
                    onSelected: (_) => c.setDifficulty(Difficulty.beginner)),
                ChoiceChip(
                    label: const Text('Intermediate'),
                    selected: c.difficulty == Difficulty.intermediate,
                    onSelected: (_) =>
                        c.setDifficulty(Difficulty.intermediate)),
                ChoiceChip(
                    label: const Text('Advanced'),
                    selected: c.difficulty == Difficulty.advanced,
                    onSelected: (_) => c.setDifficulty(Difficulty.advanced)),
                const SizedBox(width: 12),
                Chip(label: Text('Savol: ${c.idx + 1}/${c.total}')),
                Chip(label: Text('Ball: ${c.score}')),
                Chip(label: Text('Xatolar: ${c.wrongIds.length}')),
              ]),
              const SizedBox(height: 8),
              LinearPercentIndicator(
                lineHeight: 8,
                percent: c.total == 0 ? 0 : (c.idx + 1) / c.total,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: c.completed ? _resultCard(c) : _questionCard(c),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                    child: OutlinedButton.icon(
                        icon: const Icon(Icons.restart_alt),
                        label: const Text('Restart'),
                        onPressed: () => c.restart(clearSave: true))),
                const SizedBox(width: 8),
                Expanded(
                    child: FilledButton.icon(
                        icon: Icon(c.completed ? Icons.reviews : Icons.send),
                        label: Text(c.completed ? 'Review wrong' : 'Submit'),
                        onPressed: c.completed
                            ? (c.wrongIds.isEmpty ? null : c.reviewWrong)
                            : (c.canSubmit ? c.submit : null))),
                const SizedBox(width: 8),
                if (!c.completed)
                  Expanded(
                      child: FilledButton.tonalIcon(
                          icon: const Icon(Icons.navigate_next),
                          label: const Text('Next'),
                          onPressed: c.showExplanation ? c.next : null)),
              ]),
            ],
          );
        },
      ),
    );
  }

  Widget _questionCard(QuizController c) {
    final q = c.current;
    // keep fill text sync
    if (q.type == QType.fill) fillCtrl.text = c.fillInput;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: SingleChildScrollView(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${q.category} • ${q.title}',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(q.prompt),
            const SizedBox(height: 12),
            if (q.type == QType.mcq)
              ...List.generate(q.options!.length, (i) {
                final isCorrect = i == q.answerIndex;
                final show = c.showExplanation;
                final sel = c.selectedMcq;
                Color? cardColor;
                if (show) {
                  if (isCorrect)
                    cardColor = Colors.green.shade100;
                  else if (sel == i) cardColor = Colors.red.shade100;
                }
                return Card(
                  color: cardColor,
                  child: RadioListTile<int>(
                    value: i,
                    groupValue: c.selectedMcq,
                    title: Text(q.options![i]),
                    onChanged: show ? null : (v) => c.selectMcq(v!),
                  ),
                );
              }),
            if (q.type == QType.tf)
              Card(
                child: SwitchListTile(
                  title: const Text('True / False'),
                  value: c.selectedTf ?? false,
                  onChanged: c.showExplanation ? null : (v) => c.selectTf(v),
                ),
              ),
            if (q.type == QType.fill)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: TextField(
                    controller: fillCtrl,
                    decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Javobni kiriting...'),
                    onChanged: (v) => c.setFill(v),
                  ),
                ),
              ),
            if (c.showExplanation) ...[
              const SizedBox(height: 10),
              Divider(),
              Row(children: [
                Icon(
                    q.isCorrect(c._userInput())
                        ? Icons.check_circle
                        : Icons.cancel,
                    color: q.isCorrect(c._userInput())
                        ? Colors.green
                        : Colors.red),
                const SizedBox(width: 8),
                Text(q.isCorrect(c._userInput()) ? 'To‘g‘ri' : 'Noto‘g‘ri')
              ]),
              const SizedBox(height: 8),
              Text('Izoh: ${q.explanation}'),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _resultCard(QuizController c) {
    final percent = c.total == 0 ? 0 : (c.score / c.total * 100).round();
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Natija', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('${c.score} / ${c.total}  — $percent%',
              style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          if (c.wrongIds.isNotEmpty)
            Text(
                'Xatolar soni: ${c.wrongIds.length}. Review tugmasini bosing.'),
        ]),
      ),
    );
  }
}

/* ================= PRACTICE (MINI CODE RUNNER) ================= */

class PracticeTask {
  final String id;
  final String title;
  final String prompt;
  final String sample;
  final String checker; // e.g. 'print:Salom', 'sum:2,3=5', 'contains:dart'
  final String hint;

  const PracticeTask(
      {required this.id,
      required this.title,
      required this.prompt,
      required this.sample,
      required this.checker,
      required this.hint});
}

final List<PracticeTask> practiceTasks = [
  PracticeTask(
    id: 'p1',
    title: "print() bilan chiqaring",
    prompt: "Konsolga 'Salom, Flutter!' yozish (print())",
    sample: "void main(){\n  print('Salom, Flutter!');\n}",
    checker: "print:Salom, Flutter!",
    hint: "print('Salom, Flutter!');",
  ),
  PracticeTask(
    id: 'p2',
    title: "sum funksiyasi",
    prompt: "int sum(int a,int b) yozing va a+b qaytaring",
    sample:
        "int sum(int a,int b){\n  return a + b;\n}\nvoid main(){\n  print(sum(2,3));\n}",
    checker: "sum:2,3=5",
    hint: "int sum(int a,int b)=>a+b;",
  ),
  PracticeTask(
    id: 'p3',
    title: "contains tekshiruvi",
    prompt: "Matn ichida 'dart' borligini tekshiring va natijani print qiling",
    sample:
        "void main(){\n  final s = 'I love dart';\n  print(s.contains('dart'));\n}",
    checker: "contains:dart",
    hint: "s.contains('dart')",
  ),
];

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});
  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  int i = 0;
  final editor = TextEditingController();
  String output = '';

  @override
  void initState() {
    super.initState();
    editor.text = practiceTasks[0].sample;
  }

  @override
  void dispose() {
    editor.dispose();
    super.dispose();
  }

  void runCode() {
    final task = practiceTasks[i];
    final code = editor.text;

    if (task.checker.startsWith('print:')) {
      final expect = task.checker.substring('print:'.length);
      final m = RegExp(r"print\s*\(\s*'([^']*)'\s*\)\s*;").firstMatch(code);
      if (m != null) {
        final got = m.group(1)!;
        setState(() => output = (got == expect)
            ? '✅ To‘g‘ri: $got'
            : "❌ Noto‘g‘ri. Kutilgan: $expect, Siz: $got");
      } else {
        setState(() => output = "❌ print('...'); format topilmadi");
      }
      return;
    }

    if (task.checker.startsWith('sum:')) {
      // simple detection whether sum defined with + usage
      final ok = RegExp(
                  r"int\s+sum\s*\(\s*int\s+\w+\s*,\s*int\s+\w+\s*\)\s*=>?\s*.*\+.*;")
              .hasMatch(code) ||
          RegExp(r"int\s+sum\s*\(\s*int\s+\w+\s*,\s*int\s+\w+\s*\)\s*\{[^}]*return[^}]*\;[^}]*\}")
              .hasMatch(code);
      setState(() => output = ok
          ? '✅ To‘g‘ri (sum qaytardi 5 uchun)'
          : '❌ sum funksiyasi topilmadi yoki noto‘g‘ri');
      return;
    }

    if (task.checker.startsWith('contains:')) {
      final token = task.checker.substring('contains:'.length);
      final m = RegExp(r"print\s*\(\s*([^;]+)\s*\)\s*;").firstMatch(code);
      if (m != null) {
        final inner = m.group(1)!;
        setState(() => output = inner.contains(".contains('$token')")
            ? "✅ To‘g‘ri .contains('$token')"
            : "❌ .contains('$token') ishlatilmagan");
      } else {
        setState(() => output = "❌ print(...) topilmadi");
      }
      return;
    }

    setState(() => output = 'ℹ️ Bu tip uchun checker mavjud emas');
  }

  void nextTask() {
    if (i < practiceTasks.length - 1) {
      setState(() {
        i++;
        editor.text = practiceTasks[i].sample;
        output = '';
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Barcha vazifalar tugadi')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = practiceTasks[i];
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(children: [
        Card(
            child: ListTile(
                title: Text(t.title),
                subtitle: Text(t.prompt),
                trailing:
                    Chip(label: Text('${i + 1}/${practiceTasks.length}')))),
        const SizedBox(height: 8),
        Expanded(
            child: Card(
                child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: TextField(
                        controller: editor,
                        expands: true,
                        maxLines: null,
                        decoration:
                            const InputDecoration(border: InputBorder.none))))),
        const SizedBox(height: 8),
        Card(
            color: Colors.black,
            child: Padding(
                padding: const EdgeInsets.all(8),
                child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                        output.isEmpty ? 'Natija bu yerda chiqadi...' : output,
                        style: const TextStyle(color: Colors.greenAccent))))),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.help_outline),
              label: const Text('Maslahat'),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Hint'),
                    content: Text(t.hint),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Yopish'))
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
              child: FilledButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Run'),
                  onPressed: runCode)),
          const SizedBox(width: 8),
          Expanded(
              child: FilledButton.tonalIcon(
                  icon: const Icon(Icons.navigate_next),
                  label: const Text('Keyingi'),
                  onPressed: nextTask)),
        ])
      ]),
    );
  }
}

/* ================= LEARN SCREEN ================= */

class LearnScreen extends StatelessWidget {
  LearnScreen({super.key});
  final lessons = const [
    {
      'title': 'Dart nima?',
      'body':
          'Dart — Google tomonidan ishlab chiqilgan til. Null safety, OOP, async/await mavjud.'
    },
    {
      'title': 'Flutter nima?',
      'body': 'Flutter — cross-platform UI framework. Hamma narsa Widget.'
    },
    {
      'title': 'Stateful vs Stateless',
      'body':
          'Stateless — o‘zgarmas; Stateful — holat saqlanadi va setState() bilan yangilanadi.'
    },
    {
      'title': 'Layout',
      'body': 'Row — horizontal, Column — vertical, Stack — ustma-ust.'
    },
    {
      'title': 'Navigation',
      'body': 'Navigator.push / pop orqali sahifalar almashinuvi.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: lessons.length,
      itemBuilder: (_, i) {
        final l = lessons[i];
        return Card(
            child: ListTile(
                leading: const Icon(Icons.menu_book),
                title: Text(l['title']!),
                subtitle: Text(l['body']!)));
      },
    );
  }
}

/* ================= CREATOR SCREEN ================= */

class CreatorScreen extends StatelessWidget {
  CreatorScreen({super.key});
  final links = const [
    {
      'title': 'LinkedIn',
      'subtitle': 'Jasurbek',
      'url':
          'https://www.linkedin.com/in/jasurbek-jo-lanboyev-74b758351?utm_source=share&utm_campaign=share_via&utm_content=profile&utm_medium=android_app',
      'icon': Icons.link
    },
    {
      'title': 'Instagram',
      'subtitle': '@jasurbek.official.uz',
      'url': 'https://www.instagram.com/jasurbek.official.uz',
      'icon': Icons.camera_alt
    },
    {
      'title': 'YouTube',
      'subtitle': 'Jasurbek_Jolanboyev',
      'url': 'https://www.youtube.com/@Jasurbek_Jolanboyev',
      'icon': Icons.video_library
    },
    {
      'title': 'Telegram',
      'subtitle': '@Vscoderr',
      'url': 'https://t.me/Vscoderr',
      'icon': Icons.telegram
    },
  ];

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'URL ochilmadi';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      Card(
          child: ListTile(
              leading: const CircleAvatar(child: Text('J')),
              title: const Text('Yaratuvchi: Jasurbek Jolanboyev'),
              subtitle: const Text('Taklif va hamkorlik uchun bog‘laning'))),
      const SizedBox(height: 8),
      ...links
          .map((l) => Card(
                  child: ListTile(
                leading: Icon(l['icon'] as IconData,
                    color: Theme.of(context).colorScheme.primary),
                title: Text(l['title'] as String),
                subtitle: Text(l['subtitle'] as String),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => _open(l['url'] as String),
              )))
          .toList(),
    ]);
  }
}
