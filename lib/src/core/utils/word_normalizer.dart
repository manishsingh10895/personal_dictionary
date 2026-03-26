class WordNormalizer {
  static String normalize(String value) {
    return value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  }

  static String display(String value) {
    return value.trim().replaceAll(RegExp(r'\s+'), ' ');
  }
}
