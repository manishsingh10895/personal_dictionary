import 'package:flutter/services.dart';

abstract class UrlOpener {
  Future<bool> openExternal(String url);
}

class PlatformUrlOpener implements UrlOpener {
  static const MethodChannel _channel = MethodChannel('adicty/browser');

  @override
  Future<bool> openExternal(String url) async {
    final opened = await _channel.invokeMethod<bool>(
      'openUrl',
      <String, Object>{'url': url},
    );
    return opened ?? false;
  }
}
