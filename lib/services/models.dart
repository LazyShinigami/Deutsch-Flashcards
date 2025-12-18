class Word {
  int id;
  String word, meaning, usage, category;
  String? pinned = '';
  Word({
    required this.id,
    required this.word,
    required this.meaning,
    required this.usage,
    required this.category,
    this.pinned,
  });
}
