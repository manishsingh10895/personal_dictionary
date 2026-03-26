import 'package:flutter/services.dart';

class ProcessTextService {
  static const MethodChannel _methodChannel = MethodChannel(
    'adicty/process_text',
  );
  static const EventChannel _eventChannel = EventChannel(
    'adicty/process_text/events',
  );

  Stream<String> get selectedTextStream {
    return _eventChannel
        .receiveBroadcastStream()
        .map((event) => event is String ? _sanitize(event) : '')
        .where((value) => value.isNotEmpty);
  }

  Future<String?> getInitialSelectedText() async {
    final value = await _methodChannel.invokeMethod<String>(
      'getInitialSelectedText',
    );
    if (value == null) {
      return null;
    }

    final sanitized = _sanitize(value);
    return sanitized.isEmpty ? null : sanitized;
  }

  String _sanitize(String value) {
    return value.trim();
  }
}
