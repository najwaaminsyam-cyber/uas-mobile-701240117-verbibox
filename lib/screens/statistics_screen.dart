import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/word_provider.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    final words = provider.words;
    final memorized = words.where((w) => w.isMemorized).length;

    final perType = <String, int>{};
    for (final w in words) {
      perType[w.type] = (perType[w.type] ?? 0) + 1;
    }

    Widget item(String label, int value) => Card(
      child: ListTile(title: Text(label), trailing: Text('$value')),
    );

    Widget content;
    if (provider.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (provider.error != null) {
      content = Center(child: Text(provider.error!));
    } else if (words.isEmpty) {
      content = const Center(child: Text('Belum ada data'));
    } else {
      content = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          item('Total kata', words.length),
          item('Sudah hafal', memorized),
          item('Belum hafal', words.length - memorized),
          const SizedBox(height: 16),
          Text(
            'Per jenis kata',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final entry in perType.entries) item(entry.key, entry.value),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: content,
    );
  }
}
