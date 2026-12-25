import 'package:material_ui/material_ui.dart';

import '../models/word.dart';

class WordCard extends StatelessWidget {
  const WordCard({super.key, required this.word, required this.onTap});

  final Word word;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        title: Text(word.english),
        subtitle: Text(word.meaning),
        trailing: word.isMemorized
            ? const Icon(Icons.check_circle, color: Colors.green)
            : null,
        onTap: onTap,
      ),
    );
  }
}
