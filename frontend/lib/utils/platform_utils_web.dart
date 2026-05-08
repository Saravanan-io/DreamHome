import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;
import 'package:web/web.dart' as web;

class PlatformUtilsImpl {
  static final Map<String, web.HTMLIFrameElement> _iframes = {};

  static void registerView(String viewId, String url, Function(String) onReady) {
    ui_web.platformViewRegistry.registerViewFactory(viewId, (int vid) {
      final iframe = web.HTMLIFrameElement()
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.border = 'none'
        ..src = url;
      
      _iframes[viewId] = iframe;

      web.window.addEventListener('message', (web.Event event) {
        final msg = event as web.MessageEvent;
        if (msg.data.toString() == 'viewer_ready') {
          onReady(viewId);
        }
      }.toJS);
      
      return iframe;
    });
  }

  static void sendData(String viewId, dynamic data) {
    final iframe = _iframes[viewId];
    if (iframe != null) {
      iframe.contentWindow?.postMessage(
        json.encode({'type': 'render', 'data': data}).toJS, '*'.toJS);
    }
  }

  static void triggerDownload(String filename, String content) {
    final bytes  = utf8.encode(content);
    final blob   = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: 'text/plain'));
    final url    = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()..href = url..download = filename;
    web.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(url);
  }
}
