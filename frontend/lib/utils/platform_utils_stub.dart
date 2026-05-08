class PlatformUtilsImpl {
  static void registerView(String viewId, String url, Function(String) onReady) {
    // No-op on native
  }
  
  static void sendData(String viewId, dynamic data) {
    // No-op on native
  }

  static void triggerDownload(String filename, String content) {
    // No-op on native (could use path_provider/dart:io in future)
  }
}
