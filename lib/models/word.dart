class Word {
  final int? id;
  final String english;
  final String meaning;
  final String type;
  final String? example;
  final bool isMemorized;
  final bool isSaved;

  const Word({
    this.id,
    required this.english,
    required this.meaning,
    required this.type,
    this.example,
    this.isMemorized = false,
    this.isSaved = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'english': english,
    'meaning': meaning,
    'type': type,
    'example': example,
    'isMemorized': isMemorized ? 1 : 0,
    'isSaved': isSaved ? 1 : 0,
  };

  factory Word.fromMap(Map<String, dynamic> map) => Word(
    id: map['id'] as int?,
    english: map['english'] as String,
    meaning: map['meaning'] as String,
    type: map['type'] as String,
    example: map['example'] as String?,
    isMemorized: map['isMemorized'] == 1,
    isSaved: map['isSaved'] == 1,
  );
}
