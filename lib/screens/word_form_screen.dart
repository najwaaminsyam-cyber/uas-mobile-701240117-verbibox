import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/word.dart';
import '../providers/word_provider.dart';

class WordFormScreen extends StatefulWidget {
  const WordFormScreen({super.key, this.word});

  final Word? word;

  @override
  State<WordFormScreen> createState() => _WordFormScreenState();
}

class _WordFormScreenState extends State<WordFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _english = TextEditingController(text: widget.word?.english);
  late final _meaning = TextEditingController(text: widget.word?.meaning);
  late final _example = TextEditingController(text: widget.word?.example);
  late String _type = widget.word?.type ?? 'Noun';
  bool _saving = false;

  @override
  void dispose() {
    _english.dispose();
    _meaning.dispose();
    _example.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Wajib diisi' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final word = Word(
      id: widget.word?.id,
      english: _english.text.trim(),
      meaning: _meaning.text.trim(),
      type: _type,
      example: _example.text.trim(),
      isMemorized: widget.word?.isMemorized ?? false,
      isSaved: widget.word?.isSaved ?? false,
    );

    try {
      final provider = context.read<WordProvider>();
      if (widget.word == null) {
        await provider.addWord(word);
      } else {
        await provider.updateWord(word);
      }
      if (mounted) Navigator.pop(context, word);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Gagal menyimpan kata')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.word == null ? 'Tambah Kata' : 'Ubah Kata'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _english,
              decoration: const InputDecoration(labelText: 'Kata Inggris'),
              validator: _required,
            ),
            TextFormField(
              controller: _meaning,
              decoration: const InputDecoration(labelText: 'Arti Indonesia'),
              validator: _required,
            ),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Jenis kata'),
              items: [
                'Noun',
                'Verb',
                'Adjective',
                'Adverb',
                'Lainnya',
              ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (value) => _type = value!,
            ),
            TextFormField(
              controller: _example,
              decoration: const InputDecoration(
                labelText: 'Contoh kalimat (opsional)',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
