import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../domain/sync_settings.dart';
import '../domain/sync_snapshot_request.dart';
import '../domain/sync_snapshot_response.dart';
import 'sync_exception.dart';

class SyncApiClient {
  SyncApiClient({required http.Client client}) : _client = client;

  final http.Client _client;

  Future<void> testConnection(SyncSettings settings) async {
    await _sendRequest(
      () => _client.get(
        Uri.parse('${_normalizeBaseUrl(settings.baseUrl)}/v1/health'),
      ),
    );
    await restoreSnapshot(settings);
  }

  Future<SyncSnapshotResponse> syncSnapshot(
    SyncSettings settings,
    SyncSnapshotRequest request,
  ) async {
    final response = await _sendRequest(
      () => _client.post(
        Uri.parse('${_normalizeBaseUrl(settings.baseUrl)}/v1/sync'),
        headers: _headers(settings),
        body: jsonEncode(request.toJson()),
      ),
    );
    return _parseSnapshotResponse(response);
  }

  Future<SyncSnapshotResponse> restoreSnapshot(SyncSettings settings) async {
    final response = await _sendRequest(
      () => _client.get(
        Uri.parse('${_normalizeBaseUrl(settings.baseUrl)}/v1/restore'),
        headers: _headers(settings),
      ),
    );
    return _parseSnapshotResponse(response);
  }

  Future<http.Response> _sendRequest(
    Future<http.Response> Function() action,
  ) async {
    try {
      return await action();
    } on SocketException {
      throw const SyncException('Could not reach the sync server.');
    } on http.ClientException {
      throw const SyncException('Could not reach the sync server.');
    } on FormatException {
      throw const SyncException('The server URL is not valid.');
    }
  }

  SyncSnapshotResponse _parseSnapshotResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SyncException(
        _extractMessage(response.body) ??
            'The sync server rejected the request.',
      );
    }

    final jsonBody = jsonDecode(response.body) as Map<String, dynamic>;
    return SyncSnapshotResponse.fromJson(jsonBody);
  }

  Map<String, String> _headers(SyncSettings settings) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${settings.bearerToken.trim()}',
    };
  }

  String _normalizeBaseUrl(String baseUrl) {
    final sanitized = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (sanitized.isEmpty) {
      throw const SyncException('Add your server URL before syncing.');
    }
    return sanitized;
  }

  String? _extractMessage(String body) {
    if (body.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'];
        if (message is String && message.isNotEmpty) {
          return message;
        }
      }
    } catch (_) {
      return null;
    }

    return null;
  }
}
