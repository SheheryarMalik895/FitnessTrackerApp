/// Up to two initials for an avatar, e.g. "Alex Johnson" -> "AJ".
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return '?';

  String firstChars(String word, int count) =>
      String.fromCharCodes(word.runes.take(count));

  final initials = words.length > 1
      ? firstChars(words[0], 1) + firstChars(words[1], 1)
      : firstChars(words[0], 2);
  return initials.toUpperCase();
}
