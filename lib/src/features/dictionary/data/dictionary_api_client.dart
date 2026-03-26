import 'dart:convert';

import 'package:http/http.dart' as http;

import 'dictionary_lookup_exception.dart';
import 'dictionary_lookup_payload.dart';

class DictionaryApiClient {
  DictionaryApiClient({required http.Client client}) : _client = client;

  final http.Client _client;

  Future<DictionaryLookupPayload> lookupWord(String word) async {
    final uri = Uri.https(
      'api.dictionaryapi.dev',
      '/api/v2/entries/en/${Uri.encodeComponent(word)}',
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw const DictionaryLookupException(
        'No definition was returned for that word.',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List || decoded.isEmpty) {
      throw const DictionaryLookupException(
        'The dictionary response could not be understood.',
      );
    }

    final firstEntry = decoded.first;
    if (firstEntry is! Map<String, dynamic>) {
      throw const DictionaryLookupException(
        'The dictionary response was missing entry data.',
      );
    }

    final phonetic = _extractPhonetic(firstEntry);
    final meaning = _extractFirstDefinition(firstEntry);
    final source = _extractSource(firstEntry);

    if (meaning == null || meaning.definition.isEmpty) {
      throw const DictionaryLookupException(
        'No usable definition was returned for that word.',
      );
    }

    return DictionaryLookupPayload(
      definition: meaning.definition,
      example: meaning.example,
      phonetic: phonetic,
      source: source,
      rawPayload: jsonEncode(decoded),
    );
  }

  _Meaning? _extractFirstDefinition(Map<String, dynamic> entry) {
    final meanings = entry['meanings'];
    if (meanings is! List) {
      return null;
    }

    for (final meaning in meanings) {
      if (meaning is! Map<String, dynamic>) {
        continue;
      }

      final definitions = meaning['definitions'];
      if (definitions is! List) {
        continue;
      }

      for (final definition in definitions) {
        if (definition is! Map<String, dynamic>) {
          continue;
        }

        final value = definition['definition']?.toString().trim();
        if (value == null || value.isEmpty) {
          continue;
        }

        final example = definition['example']?.toString().trim();
        return _Meaning(definition: value, example: example);
      }
    }

    return null;
  }

  String? _extractPhonetic(Map<String, dynamic> entry) {
    final phonetic = entry['phonetic']?.toString().trim();
    if (phonetic != null && phonetic.isNotEmpty) {
      return phonetic;
    }

    final phonetics = entry['phonetics'];
    if (phonetics is! List) {
      return null;
    }

    for (final item in phonetics) {
      if (item is! Map<String, dynamic>) {
        continue;
      }

      final text = item['text']?.toString().trim();
      if (text != null && text.isNotEmpty) {
        return text;
      }
    }

    return null;
  }

  String _extractSource(Map<String, dynamic> entry) {
    final sourceUrls = entry['sourceUrls'];
    if (sourceUrls is List && sourceUrls.isNotEmpty) {
      final value = sourceUrls.first?.toString().trim();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }

    return 'https://dictionaryapi.dev/';
  }
}

class _Meaning {
  const _Meaning({required this.definition, required this.example});

  final String definition;
  final String? example;
}
