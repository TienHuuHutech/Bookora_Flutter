import 'package:flutter/foundation.dart' show kIsWeb;

class ParaUtil {
  static const String webUrl = 'https://localhost:7299/api';
  static const String androidUrl = 'http://10.0.2.2:5144/api';

  static String get baseUrl {
    if (kIsWeb) {
      return webUrl;
    } else {
      return androidUrl;
    }
  }
}
