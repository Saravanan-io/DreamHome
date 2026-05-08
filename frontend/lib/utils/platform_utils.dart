import 'package:flutter/foundation.dart';

abstract class PlatformUtils {
  static void registerView(String viewId, dynamic element) {
    throw UnsupportedError('Platform not supported');
  }
  
  static dynamic postMessage(dynamic window, String message, String targetOrigin) {
    throw UnsupportedError('Platform not supported');
  }
}
