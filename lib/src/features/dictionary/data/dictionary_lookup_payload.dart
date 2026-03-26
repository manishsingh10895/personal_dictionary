class DictionaryLookupPayload {
  const DictionaryLookupPayload({
    required this.definition,
    required this.source,
    required this.rawPayload,
    this.example,
    this.phonetic,
  });

  final String definition;
  final String? example;
  final String? phonetic;
  final String source;
  final String rawPayload;
}
