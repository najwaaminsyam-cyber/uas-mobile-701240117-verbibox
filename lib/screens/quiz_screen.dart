import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/word.dart';
import '../providers/word_provider.dart';
import '../widgets/mode_card.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _answer = TextEditingController();
  List<Word> _questions = [];
  List<String> _options = [];
  bool _typing = false;
  bool _checked = false;
  String? _selected;
  int _index = 0;
  int _score = 0;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  // Maks. 15 soal, kata yang belum muncul didahulukan
  Future<void> _start(bool typing) async {
    final words = context.read<WordProvider>().words;
    final prefs = await SharedPreferences.getInstance();
    final asked = (prefs.getStringList('quiz_asked') ?? []).toSet();

    final unseen = words.where((w) => !asked.contains('${w.id}')).toList()
      ..shuffle();
    final seen = words.where((w) => asked.contains('${w.id}')).toList()
      ..shuffle();
    final chosen = [...unseen, ...seen].take(15).toList()..shuffle();
    final ids = chosen.map((w) => '${w.id}').toList();
    await prefs.setStringList(
      'quiz_asked',
      unseen.length >= 15 ? [...asked, ...ids] : ids,
    );

    if (!mounted) return;
    setState(() {
      _typing = typing;
      _questions = chosen;
      _index = 0;
      _score = 0;
      _prepare();
    });
  }

  void _prepare() {
    _checked = false;
    _selected = null;
    _answer.clear();
    if (_typing || _index >= _questions.length) return;

    final correct = _questions[_index].meaning;
    final wrong =
        context.read<WordProvider>().words.map((w) => w.meaning).toSet()
          ..remove(correct);
    final picked = wrong.toList()..shuffle();
    _options = [correct, ...picked.take(3)]..shuffle();
  }

  bool _isCorrect(Word word) {
    String clean(String text) => text.trim().toLowerCase();
    if (!_typing) return _selected == word.meaning;

    final given = clean(_answer.text);
    return given == clean(word.meaning) ||
        word.meaning.split(',').map(clean).contains(given);
  }

  void _check() {
    setState(() {
      _checked = true;
      if (_isCorrect(_questions[_index])) _score++;
    });
  }

  Widget _menu(List<Word> words) {
    final enough = words.map((w) => w.meaning).toSet().length >= 4;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(24),
      children: [
        ModeCard(
          icon: Icons.checklist,
          label: 'Pilihan Ganda',
          color: Colors.indigoAccent,
          onTap: enough ? () => _start(false) : null,
        ),
        const SizedBox(height: 16),
        ModeCard(
          icon: Icons.edit_square,
          label: 'Isian',
          color: Colors.redAccent,
          onTap: () => _start(true),
        ),
        if (!enough) ...[
          const SizedBox(height: 16),
          const Text(
            'Pilihan ganda butuh minimal 4 arti berbeda',
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _result() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Text(
            'Skor: $_score dari ${_questions.length}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          FilledButton(
            onPressed: () => _start(_typing),
            child: const Text('Latihan lagi'),
          ),
          TextButton(
            onPressed: () => setState(() => _questions = []),
            child: const Text('Ganti mode'),
          ),
        ],
      ),
    );
  }

  Widget _question() {
    final word = _questions[_index];
    final ready = _typing ? _answer.text.trim().isNotEmpty : _selected != null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Soal ${_index + 1} dari ${_questions.length}'),
        const SizedBox(height: 16),
        Text(
          'Apa arti dari "${word.english}"?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        if (_typing)
          TextField(
            key: ValueKey(_index),
            controller: _answer,
            enabled: !_checked,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Ketik artinya',
              border: OutlineInputBorder(),
            ),
          )
        else
          for (final option in _options)
            Card(
              color: _checked && option == word.meaning
                  ? Colors.green.shade100
                  : option == _selected
                  ? (_checked ? Colors.red.shade100 : Colors.indigo.shade100)
                  : null,
              child: ListTile(
                title: Text(
                  option,
                  style: TextStyle(
                    color:
                        option == _selected ||
                            (_checked && option == word.meaning)
                        ? Colors.black
                        : null,
                  ),
                ),
                onTap: _checked
                    ? null
                    : () => setState(() => _selected = option),
              ),
            ),
        const SizedBox(height: 16),
        if (_checked) ...[
          Text(
            _isCorrect(word)
                ? 'Benar!'
                : 'Belum tepat. Jawaban yang benar: ${word.meaning}',
            style: TextStyle(
              color: _isCorrect(word) ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
        ],
        FilledButton(
          onPressed: _checked
              ? () => setState(() {
                  _index++;
                  _prepare();
                })
              : (ready ? _check : null),
          child: Text(_checked ? 'Lanjut' : 'Periksa'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();

    Widget content;
    if (provider.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (provider.error != null) {
      content = Center(child: Text(provider.error!));
    } else if (provider.words.isEmpty) {
      content = const Center(child: Text('Belum ada kosakata'));
    } else if (_questions.isEmpty) {
      content = Center(child: _menu(provider.words));
    } else if (_index >= _questions.length) {
      content = _result();
    } else {
      content = _question();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset('assets/splash_transparent.png', width: 64),
          ),
        ],
      ),
      body: content,
    );
  }
}
