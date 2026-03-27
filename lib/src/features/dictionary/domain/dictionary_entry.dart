class DictionaryEntry {
  const DictionaryEntry({
    required this.id,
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

  final int? id;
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

  bool get isDeleted => deletedAt != null;

  DictionaryEntry copyWith({
    int? id,
    String? entryUuid,
    String? word,
    String? normalizedWord,
    bool? isFavorite,
    String? definition,
    String? example,
    String? phonetic,
    String? source,
    String? rawPayload,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    DateTime? syncedAt,
    bool clearSyncedAt = false,
  }) {
    return DictionaryEntry(
      id: id ?? this.id,
      entryUuid: entryUuid ?? this.entryUuid,
      word: word ?? this.word,
      normalizedWord: normalizedWord ?? this.normalizedWord,
      isFavorite: isFavorite ?? this.isFavorite,
      definition: definition ?? this.definition,
      example: example ?? this.example,
      phonetic: phonetic ?? this.phonetic,
      source: source ?? this.source,
      rawPayload: rawPayload ?? this.rawPayload,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : deletedAt ?? this.deletedAt,
      syncedAt: clearSyncedAt ? null : syncedAt ?? this.syncedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'entry_uuid': entryUuid,
      'word': word,
      'normalized_word': normalizedWord,
      'is_favorite': isFavorite ? 1 : 0,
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

  factory DictionaryEntry.fromMap(Map<String, Object?> map) {
    return DictionaryEntry(
      id: map['id'] as int?,
      entryUuid: map['entry_uuid'] as String,
      word: map['word'] as String,
      normalizedWord: map['normalized_word'] as String,
      isFavorite: switch (map['is_favorite']) {
        final int value => value == 1,
        final bool value => value,
        _ => false,
      },
      definition: map['definition'] as String,
      example: map['example'] as String?,
      phonetic: map['phonetic'] as String?,
      source: map['source'] as String,
      rawPayload: map['raw_payload'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      deletedAt: switch (map['deleted_at']) {
        final String value => DateTime.parse(value),
        _ => null,
      },
      syncedAt: switch (map['synced_at']) {
        final String value => DateTime.parse(value),
        _ => null,
      },
    );
  }
}
