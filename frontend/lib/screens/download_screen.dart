import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../utils/platform_interop.dart';

class DownloadScreen extends StatelessWidget {
  final Map<String, dynamic> projectData;
  const DownloadScreen({super.key, required this.projectData});

  String _fmtDate(String? raw) {
    if (raw == null) return '—';
    try { final d = DateTime.parse(raw); return '${d.day}/${d.month}/${d.year}'; }
    catch (_) { return raw; }
  }

  @override
  Widget build(BuildContext context) {
    final name      = projectData['name'] ?? 'My Project';
    final createdAt = _fmtDate(projectData['created_at']?.toString());

    final reports = [
      _Report(Icons.picture_as_pdf_outlined,  'Full Project Report',    'PDF · Vastu + Estimation + Structural', AppColors.teal,       AppColors.tealSoft),
      _Report(Icons.view_in_ar_rounded,        '3D Model (JSON)',         'Raw model data for 3D viewer',          AppColors.slate,      AppColors.slateSoft),
      _Report(Icons.self_improvement_outlined, 'Vastu Analysis',          'Detailed Shastra compliance report',    AppColors.plum,       AppColors.plumSoft),
      _Report(Icons.table_chart_outlined,      'Cost Estimate Sheet',     'Room-wise breakdown · CSV format',      AppColors.gold,       AppColors.goldSoft),
    ];

    return Container(
      color: AppColors.bg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(name, createdAt).animate().fadeIn(),
            const SizedBox(height: 18),
            _buildProjectCard(context, name, createdAt).animate().fadeIn(delay: 100.ms).slideY(begin: 0.04, end: 0),
            const SizedBox(height: 24),
            Row(children: [
              Container(width: 3, height: 15,
                  decoration: BoxDecoration(color: AppColors.beige, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              const Text('Individual Downloads',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
            ]).animate().fadeIn(delay: 140.ms),
            const SizedBox(height: 12),
            ...reports.asMap().entries.map((e) => _ReportTile(
                  report: e.value, delay: 165 + e.key * 50,
                  onTap: () => _downloadSingle(context, e.value.label, projectData),
                )),
            const SizedBox(height: 22),
            _buildInfoBox().animate().fadeIn(delay: 380.ms),
            const SizedBox(height: 44),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String name, String date) {
    return Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Download Report',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.3, fontFamily: 'Poppins')),
        Text('$name · $date', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: 'Poppins')),
      ])),
    ]);
  }

  Widget _buildProjectCard(BuildContext context, String name, String date) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: AppColors.textPrimary, borderRadius: BorderRadius.circular(AppRadius.xl)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(AppRadius.md)),
            child: const Icon(Icons.folder_zip_outlined, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
            Text('Generated: $date', style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 11, fontFamily: 'Poppins')),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: AppColors.beige.withOpacity(0.2), borderRadius: BorderRadius.circular(AppRadius.xxl)),
            child: const Row(children: [
              Icon(Icons.check_circle, color: AppColors.beige, size: 12),
              SizedBox(width: 4),
              Text('Ready', style: TextStyle(color: AppColors.beige, fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () => _downloadAll(context, projectData),
          child: Container(
            height: 46,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.xxl)),
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.download_rounded, color: AppColors.textPrimary, size: 17),
              SizedBox(width: 8),
              Text('Download All Reports',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _buildInfoBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.beigeLight, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.info_outline, color: AppColors.beigeDeep, size: 14),
          SizedBox(width: 7),
          Text('About Downloads', style: TextStyle(color: AppColors.beigeDeep, fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
        ]),
        const SizedBox(height: 10),
        _infoRow('Full Report', 'Complete analysis in readable text format'),
        _infoRow('3D Model',   'JSON data for 3D visualization tools'),
        _infoRow('Vastu PDF',  'Detailed Shastra compliance breakdown'),
        _infoRow('Cost Sheet', 'Room-wise material & labor estimate'),
      ]),
    );
  }

  Widget _infoRow(String label, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(margin: const EdgeInsets.only(top: 5), width: 4, height: 4,
            decoration: const BoxDecoration(color: AppColors.beige, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(color: AppColors.beigeDeep, fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
        Expanded(child: Text(desc, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontFamily: 'Poppins'))),
      ]),
    );
  }

  // ── Download logic ────────────────────────────────────────────────────────
  void _downloadAll(BuildContext ctx, Map<String, dynamic> data) {
    final name  = data['name'] ?? 'Project';
    final model = data['model_data'] ?? {};
    final cost  = model['_cost'] ?? {};
    final vastu = model['_vastu'] ?? {};

    final buf = StringBuffer();
    buf.writeln('==========================================');
    buf.writeln('       PLANX ARCHITECTURAL REPORT        ');
    buf.writeln('==========================================');
    buf.writeln('Project: $name');
    buf.writeln('Date:    ${DateTime.now().toString().split('.')[0]}');
    buf.writeln('------------------------------------------\n');
    buf.writeln('💰 CONSTRUCTION COST ESTIMATES');
    buf.writeln('------------------------------');
    if (cost['estimates'] != null) {
      final est = cost['estimates'];
      buf.writeln('Basic Package:    ₹${est['basic'] ?? 'N/A'}');
      buf.writeln('Standard Package: ₹${est['standard'] ?? 'N/A'}');
      buf.writeln('Premium Package:  ₹${est['premium'] ?? 'N/A'}');
    } else { buf.writeln('No cost data available.'); }
    buf.writeln('\n🧿 VASTU SHASTRA ANALYSIS');
    buf.writeln('-------------------------');
    buf.writeln('Score: ${vastu['score'] ?? 'N/A'}/100  Grade: ${vastu['grade'] ?? 'N/A'}');
    for (var s in (vastu['strengths'] ?? [])) { buf.writeln('✓ $s'); }
    for (var v in (vastu['violations'] ?? [])) { buf.writeln('! $v'); }
    for (var r in (vastu['suggestions'] ?? [])) { buf.writeln('• $r'); }
    buf.writeln('\n==========================================');
    buf.writeln('       Generated by PlanX AI v1.0        ');
    buf.writeln('==========================================');

    if (kIsWeb) {
      PlatformUtilsImpl.triggerDownload('${name.toString().toLowerCase().replaceAll(' ', '_')}_report.txt', buf.toString());
    }
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: const Row(children: [
        Icon(Icons.download_done_rounded, color: Colors.white, size: 17),
        SizedBox(width: 9),
        Text('Downloading report…', style: TextStyle(fontFamily: 'Poppins')),
      ]),
      backgroundColor: AppColors.sage,
    ));
  }

  void _downloadSingle(BuildContext ctx, String label, Map<String, dynamic> data) {
    if (kIsWeb) {
      PlatformUtilsImpl.triggerDownload('${label.toLowerCase().replaceAll(' ', '_')}.json', json.encode(data));
    }
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.download_rounded, color: Colors.white, size: 17),
        const SizedBox(width: 9),
        Text('Downloading $label…', style: const TextStyle(fontFamily: 'Poppins')),
      ]),
      backgroundColor: AppColors.textPrimary,
    ));
  }
}

// ─── Models ───────────────────────────────────────────────────────────────────
class _Report {
  final IconData icon;
  final String label, sub;
  final Color color, bgColor;
  const _Report(this.icon, this.label, this.sub, this.color, this.bgColor);
}

class _ReportTile extends StatelessWidget {
  final _Report report;
  final int delay;
  final VoidCallback onTap;
  const _ReportTile({required this.report, required this.delay, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
          boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 10, offset: Offset(0, 3))],
        ),
        child: Row(children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(color: report.bgColor, borderRadius: BorderRadius.circular(AppRadius.md)),
            child: Icon(report.icon, color: report.color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(report.label, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
            const SizedBox(height: 2),
            Text(report.sub, style: const TextStyle(color: AppColors.textHint, fontSize: 11, fontFamily: 'Poppins')),
          ])),
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: AppColors.bgSurface, borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: Icon(Icons.download_rounded, color: report.color, size: 16),
          ),
        ]),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: 0.03, end: 0);
  }
}
