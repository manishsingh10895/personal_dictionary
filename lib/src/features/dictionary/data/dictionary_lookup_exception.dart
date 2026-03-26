class DictionaryLookupException implements Exception {
  const DictionaryLookupException(this.message);

  final String message;

  @override
  String toString() => message;
}
