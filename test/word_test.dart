import 'package:flutter_test/flutter_test.dart';
import 'package:verbibox/models/word.dart';

void main() {
  test('toMap mengubah status menjadi angka', () {
    const word = Word(
      english: 'Happy',
      meaning: 'Bahagia',
      type: 'Adjective',
      isSaved: true,
    );

    final map = word.toMap();

    expect(map['english'], 'Happy');
    expect(map['isSaved'], 1);
    expect(map['isMemorized'], 0);
  });

  test('fromMap membaca data dari database', () {
    final word = Word.fromMap({
      'id': 1,
      'english': 'Book',
      'meaning': 'Buku',
      'type': 'Noun',
      'example': null,
      'isMemorized': 1,
      'isSaved': 0,
    });

    expect(word.id, 1);
    expect(word.meaning, 'Buku');
    expect(word.isMemorized, true);
    expect(word.isSaved, false);
  });
}
