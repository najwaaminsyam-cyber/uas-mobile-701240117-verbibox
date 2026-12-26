import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/word.dart';
import '../providers/word_provider.dart';
import 'word_form_screen.dart';

class WordDetailScreen extends StatelessWidget {
  const WordDetailScreen({super.key, required this.word});

  final Word word;

  Future<void> _delete(BuildContext context, Word current) async {
    final provider = context.read<WordProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus kata?'),
        content: Text('"${current.english}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await provider.deleteWord(current.id!);
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menghapus kata')),
      );
    }
  }

  Future<void> _setMemorized(
    BuildContext context,
    Word current,
    bool value,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<WordProvider>().updateWord(
        Word(
          id: current.id,
          english: current.english,
          meaning: current.meaning,
          type: current.type,
          example: current.example,
          isMemorized: value,
          isSaved: current.isSaved,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(const SnackBar(content: Text('Gagal menyimpan')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = context.watch<WordProvider>().words.firstWhere(
      (w) => w.id == word.id,
      orElse: () => word,
    );
    final example = current.example ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kata'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => WordFormScreen(word: current)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _delete(context, current),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            current.english,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text(current.meaning, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Text('Jenis kata: ${current.type}'),
          const SizedBox(height: 8),
          Text('Contoh: ${example.isEmpty ? '-' : example}'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Sudah hafal'),
            value: current.isMemorized,
            onChanged: (value) => _setMemorized(context, current, value),
          ),
        ],
      ),
    );
  }
}
