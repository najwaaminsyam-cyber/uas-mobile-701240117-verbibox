import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/word_provider.dart';
import '../widgets/word_card.dart';
import 'quiz_screen.dart';
import 'statistics_screen.dart';
import 'word_detail_screen.dart';
import 'word_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    final words = provider.filteredWords;

    Widget content;
    if (provider.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (provider.error != null) {
      content = Center(child: Text(provider.error!));
    } else if (provider.words.isEmpty) {
      content = const Center(child: Text('Belum ada kosakata'));
    } else if (words.isEmpty) {
      content = const Center(child: Text('Kata tidak ditemukan'));
    } else {
      content = ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: words.length,
        itemBuilder: (context, index) => WordCard(
          word: words[index],
          onTap: () => _open(context, WordDetailScreen(word: words[index])),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'VerbiBox',
          style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold),
        ),
        actions: [
          OutlinedButton.icon(
            icon: const Icon(Icons.quiz, size: 20),
            label: const Text('Quiz'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurface,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => _open(context, const QuizScreen()),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.bar_chart, size: 20),
            label: const Text('Stat'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurface,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => _open(context, const StatisticsScreen()),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: provider.search,
              decoration: InputDecoration(
                hintText: 'Cari kosakata...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              spacing: 8,
              children: [
                for (final type in [
                  'Semua',
                  'Disimpan',
                  'Noun',
                  'Verb',
                  'Adjective',
                  'Adverb',
                  'Lainnya',
                ])
                  ChoiceChip(
                    label: Text(type),
                    selected: provider.selectedType == type,
                    onSelected: (_) => provider.setType(type),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text('Total: ${provider.words.length} kosakata'),
          ),
          Expanded(child: content),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _open(context, const WordFormScreen()),
        child: const Icon(Icons.add),
      ),
    );
  }
}
