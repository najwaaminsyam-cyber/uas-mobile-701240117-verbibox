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
        itemCount: words.length,
        itemBuilder: (context, index) => WordCard(
          word: words[index],
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WordDetailScreen(word: words[index]),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('VerbiBox'),
        actions: [
          IconButton(
            icon: const Icon(Icons.quiz),
            tooltip: 'Quiz',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QuizScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Statistik',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatisticsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: provider.search,
              decoration: const InputDecoration(
                hintText: 'Cari kosakata...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: content),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const WordFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
