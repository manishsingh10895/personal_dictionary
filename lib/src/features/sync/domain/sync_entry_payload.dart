import '../../dictionary/domain/dictionary_entry.dart';

class SyncEntryPayload {
  const SyncEntryPayload({
    required this.entryUuid,
    required this.word,
    required this.normalizedWord,
    required this.isFavorite,
    required this.definition,
    required this.example,
    required this.phonetic,
    required this.source,
    required this.rawPayload,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
    required this.syncedAt,
  });

  final String entryUuid;
  final String word;
  final String normalizedWord;
  final bool isFavorite;
  final String definition;
  final String? example;
  final String? phonetic;
  final String source;
  final String rawPayload;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final DateTime? syncedAt;

  factory SyncEntryPayload.fromEntry(DictionaryEntry entry) {
    return SyncEntryPayload(
      entryUuid: entry.entryUuid,
      word: entry.word,
      normalizedWord: entry.normalizedWord,
      isFavorite: entry.isFavorite,
      definition: entry.definition,
      example: entry.example,
      phonetic: entry.phonetic,
      source: entry.source,
      rawPayload: entry.rawPayload,
      createdAt: entry.createdAt.toUtc(),
      updatedAt: entry.updatedAt.toUtc(),
      deletedAt: entry.deletedAt?.toUtc(),
      syncedAt: entry.syncedAt?.toUtc(),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'entry_uuid': entryUuid,
      'word': word,
      'normalized_word': normalizedWord,
      'is_favorite': isFavorite,
      'definition': definition,
      'example': example,
      'phonetic': phonetic,
      'source': source,
      'raw_payload': rawPayload,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
      'synced_at': syncedAt?.toIso8601String(),
    };
  }

  factory SyncEntryPayload.fromJson(Map<String, dynamic> json) {
    DateTime? parseNullable(String key) {
      final value = json[key];
      if (value is String && value.isNotEmpty) {
        return DateTime.parse(value).toUtc();
      }
      return null;
    }

    return SyncEntryPayload(
      entryUuid: json['entry_uuid'] as String,
      word: json['word'] as String,
      normalizedWord: json['normalized_word'] as String,
      isFavorite: json['is_favorite'] as bool? ?? false,
      definition: json['definition'] as String,
      example: json['example'] as String?,
      phonetic: json['phonetic'] as String?,
      source: json['source'] as String,
      rawPayload: json['raw_payload'] as String? ?? '{}',
      createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
      updatedAt: DateTime.parse(json['updated_at'] as String).toUtc(),
      deletedAt: parseNullable('deleted_at'),
      syncedAt: parseNullable('synced_at'),
    );
  }

  DictionaryEntry toEntry({int? id}) {
    return DictionaryEntry(
      id: id,
      entryUuid: entryUuid,
      word: word,
      normalizedWord: normalizedWord,
      isFavorite: isFavorite,
      definition: definition,
      example: example,
      phonetic: phonetic,
      source: source,
      rawPayload: rawPayload,
      createdAt: createdAt,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
      syncedAt: syncedAt,
    );
  }
}
