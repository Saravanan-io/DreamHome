import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/platform_interop.dart';

class ViewerScreen extends StatefulWidget {
  final Map<String, dynamic> projectData;
  final bool isElevation;
  final bool isStructural;
  final VoidCallback? onNavigateToVastu;
  const ViewerScreen({super.key, required this.projectData, this.isElevation = false, this.isStructural = false, this.onNavigateToVastu});

  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  late final WebViewController _mobileController;
  final String _viewId = 'viewer-iframe-${DateTime.now().millisecondsSinceEpoch}';
  dynamic _webIFrame;
  bool _isWebViewReady = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _setupWebView();
    } else {
      _setupMobileView();
    }
  }

  void _setupWebView() {
    String viewParam = '';
    if (widget.isElevation) viewParam = '?view=elevation&hideToolbar=true';
    if (widget.isStructural) viewParam = '?view=structural&hideToolbar=true';
    
    final url = 'assets/viewer/viewer.html$viewParam';
    
    PlatformUtilsImpl.registerView(_viewId, url, (id) {
      if (mounted) setState(() => _isWebViewReady = true);
      _sendDataToWeb();
    });
  }

  void _sendDataToWeb() {
    final modelData = widget.projectData['model_data'];
    if (modelData != null) {
      PlatformUtilsImpl.sendData(_viewId, modelData);
    }
  }

  void _setupMobileView() {
    String viewParam = '';
    if (widget.isElevation) viewParam = '?view=elevation&hideToolbar=true';
    if (widget.isStructural) viewParam = '?view=structural&hideToolbar=true';

    _mobileController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) {
        setState(() => _isWebViewReady = true);
        _injectData();
      }))
      ..loadFlutterAsset('assets/viewer/viewer.html$viewParam');
  }

  void _injectData() {
    if (kIsWeb) return;
    final modelData = widget.projectData['model_data'];
    final dynamic dataToSend = (modelData != null && modelData is Map && modelData.isNotEmpty) ? modelData : _getDemoModel();
    _mobileController.runJavaScript('window.renderProject(${json.encode(dataToSend)});');
    if (widget.isElevation) {
      Future.delayed(const Duration(milliseconds: 400), () => _mobileController.runJavaScript("if(window.setView) setView('elevation');"));
    } else if (widget.isStructural) {
      Future.delayed(const Duration(milliseconds: 400), () => _mobileController.runJavaScript("if(window.setView) setView('structural');"));
    }
  }

  Map<String, dynamic> _getDemoModel() {
    return {
      'project': {'name': 'Demo Home', 'width': 30, 'height': 40},
      'rooms': [
        {'name': 'Living Room', 'x': 0, 'y': 0, 'width': 15, 'height': 18},
        {'name': 'Master Bedroom', 'x': 15, 'y': 0, 'width': 15, 'height': 18},
        {'name': 'Kitchen', 'x': 0, 'y': 18, 'width': 10, 'height': 12},
        {'name': 'Dining', 'x': 10, 'y': 18, 'width': 10, 'height': 12},
        {'name': 'Bedroom 2', 'x': 20, 'y': 18, 'width': 10, 'height': 12},
        {'name': 'Bathroom', 'x': 0, 'y': 30, 'width': 10, 'height': 10},
      ],
      'walls': [], 'doors': [{'x': 7.5, 'y': 0, 'width': 3.5, 'angle': 0}],
      'windows': [{'x': 3, 'y': 0, 'width': 3, 'dir': 'z'}],
      'furnitures': [{'type': 'sofa', 'x': 7.5, 'y': 9, 'width': 8, 'height': 3, 'rotation': 0}],
    };
  }

  Future<void> _showVastuAnalysis() async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.72,
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: FutureBuilder<Map<String, dynamic>>(
          future: ApiService().analyzeVastu(widget.projectData['id'].toString()),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: AppColors.beige));
            }
            if (snapshot.hasError) {
              return Center(child: Text("Analysis failed: ${snapshot.error}",
                  style: const TextStyle(color: AppColors.terracotta)));
            }
            final vastu = snapshot.data ?? widget.projectData['vastu_data'] ?? {};
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(children: [
                Container(width: 36, height: 4,
                    decoration: BoxDecoration(color: AppColors.bgSurface, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 20),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.plumSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                    child: const Icon(Icons.compass_calibration_outlined, color: AppColors.plum, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text("Vastu Analysis",
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.beigeLight, borderRadius: BorderRadius.circular(AppRadius.xxl)),
                    child: Text("Score: ${vastu['score'] ?? 'N/A'}",
                        style: const TextStyle(color: AppColors.beigeDeep, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
                  ),
                ]),
                const SizedBox(height: 18),
                Expanded(child: ListView(physics: const BouncingScrollPhysics(), children: [
                  if (vastu['strengths'] != null)
                    _vastuTile("Strengths", List<String>.from(vastu['strengths']), AppColors.sage, AppColors.sageSoft, Icons.check_circle_outline),
                  if (vastu['violations'] != null) ...[const SizedBox(height: 10),
                    _vastuTile("Issues", List<String>.from(vastu['violations']), AppColors.terracotta, AppColors.terracottaSoft, Icons.warning_amber_rounded)],
                  if (vastu['suggestions'] != null) ...[const SizedBox(height: 10),
                    _vastuTile("Suggestions", List<String>.from(vastu['suggestions']), AppColors.gold, AppColors.goldSoft, Icons.lightbulb_outline)],
                ])),
              ]),
            );
          },
        ),
      ),
    );
  }

  Widget _vastuTile(String title, List items, Color color, Color bg, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 7),
          Text(title, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
        ]),
        const SizedBox(height: 10),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(margin: const EdgeInsets.only(top: 5), width: 5, height: 5,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 9),
            Expanded(child: Text(item.toString(),
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, height: 1.45, fontFamily: 'Poppins'))),
          ]),
        )),
      ]),
    );
  }

  Future<void> _editRooms() async {
    final List<dynamic> rooms = List.from(widget.projectData['model_data']['rooms']);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6, maxChildSize: 0.9, expand: false,
        builder: (context, sc) => Padding(
          padding: const EdgeInsets.all(22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text("Edit Rooms",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary, fontFamily: 'Poppins')),
            const SizedBox(height: 14),
            Expanded(child: ListView.builder(
              controller: sc, itemCount: rooms.length,
              itemBuilder: (context, i) {
                final room = rooms[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface, borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(room['name'], style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
                      Text("${room['width'].toStringAsFixed(1)} ft × ${room['height'].toStringAsFixed(1)} ft",
                          style: const TextStyle(color: AppColors.textHint, fontSize: 11, fontFamily: 'Poppins')),
                    ])),
                    GestureDetector(
                      onTap: () async {
                        final n = await _showRenameDialog(room['name']);
                        if (n != null) { setState(() => room['name'] = n); _injectData(); }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.beigeLight, borderRadius: BorderRadius.circular(AppRadius.sm)),
                        child: const Icon(Icons.edit, size: 15, color: AppColors.beigeDeep),
                      ),
                    ),
                  ]),
                );
              },
            )),
          ]),
        ),
      ),
    );
  }

  Future<String?> _showRenameDialog(String currentName) async {
    final controller = TextEditingController(text: currentName);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
        title: const Text("Rename Room", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
        content: TextField(controller: controller, autofocus: true,
            style: const TextStyle(color: AppColors.textPrimary, fontFamily: 'Poppins')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: AppColors.textSecondary))),
          TextButton(onPressed: () => Navigator.pop(context, controller.text),
              child: const Text("Save", style: TextStyle(color: AppColors.beigeDeep, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final modelData = widget.projectData['model_data'] as Map<String, dynamic>?;
    final floors = modelData?['floors'] as Map<String, dynamic>?;
    int roomCount = 0;
    if (floors != null) {
      floors.forEach((key, value) { if (value is Map && value['rooms'] is List) roomCount += (value['rooms'] as List).length; });
    } else {
      roomCount = ((modelData?['rooms'] as List<dynamic>?) ?? []).length;
    }

    return Container(
      color: AppColors.bg,
      child: Column(
        children: [
          // ── Header card ────────────────────────────────────────────────
          Container(
            color: AppColors.bg,
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 14),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('3D Visualization',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3, fontFamily: 'Poppins')),
                const SizedBox(height: 4),
                Row(children: [
                  const Text('Isometric render', style: TextStyle(color: AppColors.textHint, fontSize: 11, fontFamily: 'Poppins')),
                  if (roomCount > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.beigeLight, borderRadius: BorderRadius.circular(AppRadius.xxl)),
                      child: Text('$roomCount rooms', style: const TextStyle(color: AppColors.beigeDeep, fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
                    ),
                  ],
                ]),
              ])),
            ]).animate().fadeIn(duration: 300.ms),
          ),

          // ── 3D Viewer ──────────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xl),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 20, offset: Offset(0, 6))],
                  ),
                  child: Stack(children: [
                    if (kIsWeb) HtmlElementView(viewType: _viewId) else WebViewWidget(controller: _mobileController),
                    if (!_isWebViewReady)
                      Container(
                        color: AppColors.bgSurface,
                        child: const Center(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            CircularProgressIndicator(color: AppColors.beige, strokeWidth: 2),
                            SizedBox(height: 12),
                            Text('Loading 3D Model…', style: TextStyle(color: AppColors.textHint, fontSize: 12, fontFamily: 'Poppins')),
                          ]),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
