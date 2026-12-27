import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/word.dart';
import '../providers/word_provider.dart';
import '../services/tts_service.dart';

class WordCard extends StatelessWidget {
  const WordCard({super.key, required this.word, required this.onTap});

  final Word word;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (word.type) {
      'Verb' => Colors.pink,
      'Adjective' => Colors.deepOrange,
      'Adverb' => Colors.teal,
      _ => Colors.indigo,
    };

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        title: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              word.english,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                word.type,
                style: TextStyle(fontSize: 12, color: color),
              ),
            ),
          ],
        ),
        subtitle: Text(word.meaning),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (word.isMemorized)
              const Icon(Icons.check_circle, color: Colors.green),
            IconButton(
              icon: const Icon(Icons.volume_up),
              tooltip: 'Dengarkan',
              onPressed: () => TtsService.speak(word.english),
            ),
            IconButton(
              icon: Icon(
                word.isSaved ? Icons.star : Icons.star_border,
                color: Colors.pink,
              ),
              tooltip: 'Simpan kata',
              onPressed: () => context.read<WordProvider>().toggleSaved(word),
            ),
          ],
        ),
      ),
    );
  }
}
