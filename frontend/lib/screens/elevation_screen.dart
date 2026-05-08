import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../utils/platform_interop.dart';

class ElevationScreen extends StatefulWidget {
  final Map<String, dynamic> projectData;
  const ElevationScreen({super.key, required this.projectData});

  @override
  State<ElevationScreen> createState() => _ElevationScreenState();
}

class _ElevationScreenState extends State<ElevationScreen> {
  late final WebViewController _mobileController;
  final String _viewId = 'elevation-iframe-${DateTime.now().millisecondsSinceEpoch}';
  dynamic _webIFrame; // Using dynamic to avoid web-only type errors on native
  bool _isReady = false;
  int _selectedDesignIndex = 0;

  final List<Map<String, String>> _designs = [
    {
      'title': 'Premium Render',
      'image': 'modern_box_elevation_design_1777547723799.png',
      'desc': 'Clean geometric volumes with glass-to-glass corners and minimalist balconies.',
    },
    {
      'title': '3D Live View',
      'image': 'modern_box_elevation_design_1777547723799.png',
      'desc': 'Interactive 3D — rotate, zoom and explore your building from all angles.',
    },
  ];

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _setupWeb();
    } else {
      _setupMobile();
    }
  }

  void _setupWeb() {
    final url = 'assets/viewer/viewer.html?view=elevation&hideToolbar=true';
    PlatformUtilsImpl.registerView(_viewId, url, (id) {
      if (mounted) setState(() => _isReady = true);
      _sendData();
    });
  }

  void _sendData() {
    // Data sending is handled via the onReady callback in Web
  }

  void _setupMobile() {
    _mobileController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) {
        setState(() => _isReady = true);
        _injectMobile();
      }))
      ..loadFlutterAsset('assets/viewer/viewer.html?view=elevation&hideToolbar=true');
  }

  void _injectMobile() {
    final modelData = widget.projectData['model_data'];
    if (modelData == null) return;
    _mobileController.runJavaScript('window.renderProject(${json.encode(modelData)});');
    Future.delayed(const Duration(milliseconds: 400), () =>
        _mobileController.runJavaScript("if(window.setView) setView('elevation');"));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: Column(
        children: [
          // ── Header ─────────────────────────────────────────────────────
          Container(
            color: AppColors.bg,
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Elevation Design',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3, fontFamily: 'Poppins')),
                  Text(_designs[_selectedDesignIndex]['desc']!,
                      style: const TextStyle(color: AppColors.textHint, fontSize: 11, fontFamily: 'Poppins'),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ])),
                const SizedBox(width: 12),
                // Mode toggle pill
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(AppRadius.xxl),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 6)],
                  ),
                  child: Row(children: [
                    _modeBtn('Render', 0, Icons.image_outlined),
                    _modeBtn('3D', 1, Icons.view_in_ar_outlined),
                  ]),
                ),
              ]),
              const SizedBox(height: 10),
              // AI badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: AppColors.beigeLight, borderRadius: BorderRadius.circular(AppRadius.xxl)),
                child: Row(mainAxisSize: MainAxisSize.min, children: const [
                  Icon(Icons.auto_awesome, color: AppColors.beigeDeep, size: 12),
                  SizedBox(width: 5),
                  Text('AI Generated Render', style: TextStyle(color: AppColors.beigeDeep, fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
                ]),
              ),
            ]).animate().fadeIn(duration: 320.ms),
          ),

          // ── View area ──────────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xl),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 16, offset: Offset(0, 6))],
                  ),
                  child: _selectedDesignIndex == 0
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          child: Image.asset('assets/viewer/modern_box_elevation_design_1777547723799.png',
                              fit: BoxFit.cover, width: double.infinity),
                        )
                      : Stack(children: [
                          if (kIsWeb) HtmlElementView(viewType: _viewId) else WebViewWidget(controller: _mobileController),
                          if (!_isReady)
                            Container(color: AppColors.bgSurface,
                                child: const Center(child: CircularProgressIndicator(color: AppColors.beige, strokeWidth: 2))),
                        ]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeBtn(String label, int index, IconData icon) {
    final isSel = _selectedDesignIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedDesignIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSel ? AppColors.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.xxl),
        ),
        child: Row(children: [
          Icon(icon, size: 13, color: isSel ? Colors.white : AppColors.textHint),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(color: isSel ? Colors.white : AppColors.textHint, fontSize: 11, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
        ]),
      ),
    );
  }
}
