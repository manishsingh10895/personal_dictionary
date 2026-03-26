import 'package:adicty/src/platform/url_opener.dart';

class FakeUrlOpener implements UrlOpener {
  String? lastOpenedUrl;
  bool result = true;

  @override
  Future<bool> openExternal(String url) async {
    lastOpenedUrl = url;
    return result;
  }
}
