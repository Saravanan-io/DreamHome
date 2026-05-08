import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class VastuScreen extends StatefulWidget {
  final Map<String, dynamic> projectData;
  const VastuScreen({super.key, required this.projectData});

  @override
  State<VastuScreen> createState() => _VastuScreenState();
}

class _VastuScreenState extends State<VastuScreen> {
  late Future<Map<String, dynamic>> _vastuFuture;
  String _selectedLang = 'English';

  @override
  void initState() {
    super.initState();
    // Use existing data if available (e.g. from upload response)
    if (widget.projectData['vastu_data'] != null) {
      _vastuFuture = Future.value(Map<String, dynamic>.from(widget.projectData['vastu_data']));
    } else {
      _vastuFuture = ApiService().analyzeVastu(widget.projectData['id'].toString());
    }
  }

  void _fetchVastu() {
    setState(() {
      _vastuFuture = ApiService().analyzeVastu(widget.projectData['id'].toString(), lang: _selectedLang);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: FutureBuilder<Map<String, dynamic>>(
        future: _vastuFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return _loadingState();
          if (snapshot.hasError) return _errorState(snapshot.error);
          final v = snapshot.data!;
          final score = v['score'] ?? 72;
          final grade = v['grade'] ?? 'B';
          return SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader().animate().fadeIn(),
                const SizedBox(height: 18),
                _buildScoreCard(score, grade).animate().fadeIn(delay: 100.ms).slideY(begin: 0.04, end: 0),
                const SizedBox(height: 16),
                _section('Key Strengths', _selectedLang == 'Tamil' ? 'முக்கிய பலங்கள்' : 'Key Strengths',
                    List<String>.from(v['strengths'] ?? []), AppColors.sage, AppColors.sageSoft, Icons.check_circle_outline_rounded, 150),
                const SizedBox(height: 10),
                _section('Violations', _selectedLang == 'Tamil' ? 'வாஸ்து குறைபாடுகள்' : 'Violations',
                    List<String>.from(v['violations'] ?? []), AppColors.terracotta, AppColors.terracottaSoft, Icons.warning_amber_rounded, 190),
                const SizedBox(height: 10),
                _section('Suggestions', _selectedLang == 'Tamil' ? 'ஆலோசனைகள்' : 'Suggestions',
                    List<String>.from(v['suggestions'] ?? []), AppColors.gold, AppColors.goldSoft, Icons.lightbulb_outline_rounded, 230),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Vastu Report',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.3, fontFamily: 'Poppins')),
            const SizedBox(height: 3),
            const Text('AI-powered Vastu Shastra analysis',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: 'Poppins')),
          ]),
        ),
        // Language pill toggle
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            border: Border.all(color: AppColors.border),
            boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 6)],
          ),
          child: Row(children: [
            _langChip('EN', 'English'),
            _langChip('தமிழ்', 'Tamil'),
          ]),
        ),
      ],
    );
  }

  Widget _langChip(String display, String lang) {
    final sel = _selectedLang == lang;
    return GestureDetector(
      onTap: () {
        if (_selectedLang != lang) { setState(() => _selectedLang = lang); _fetchVastu(); }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: sel ? AppColors.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.xxl),
        ),
        child: Text(display, style: TextStyle(color: sel ? Colors.white : AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
      ),
    );
  }

  Widget _buildScoreCard(dynamic score, dynamic grade) {
    final n = (score as num).toInt();
    Color color;
    Color bgColor;
    String remark;
    if (n >= 80) { color = AppColors.sage; bgColor = AppColors.sageSoft; remark = 'Excellent Vastu Compliance'; }
    else if (n >= 60) { color = AppColors.gold; bgColor = AppColors.goldSoft; remark = 'Good Compliance'; }
    else { color = AppColors.terracotta; bgColor = AppColors.terracottaSoft; remark = 'Needs Improvement'; }

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(children: [
        // Score ring
        Container(
          width: 84, height: 84,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.beige, width: 3),
          ),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('$n', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, height: 1, fontFamily: 'Poppins')),
              Text('/100', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 9, fontFamily: 'Poppins')),
            ]),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppColors.beige.withOpacity(0.18), borderRadius: BorderRadius.circular(AppRadius.xxl)),
              child: Text('Grade $grade', style: const TextStyle(color: AppColors.beige, fontSize: 11, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
            ),
            const SizedBox(height: 8),
            Text(remark, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
            const SizedBox(height: 3),
            Text('Vastu Shastra Score', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11, fontFamily: 'Poppins')),
          ]),
        ),
      ]),
    );
  }

  Widget _section(String key, String title, List<String> items, Color color, Color bgColor, IconData icon, int delay) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 12, offset: Offset(0, 3))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(AppRadius.xs)),
            child: Icon(icon, color: color, size: 14),
          ),
          const SizedBox(width: 9),
          Text(title, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(AppRadius.xxl)),
            child: Text('${items.length}', style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
          ),
        ]),
        if (items.isNotEmpty) ...[
          const SizedBox(height: 12),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(margin: const EdgeInsets.only(top: 5), width: 5, height: 5,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 9),
              Expanded(child: Text(item, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12.5, height: 1.5, fontFamily: 'Poppins'))),
            ]),
          )),
        ] else ...[
          const SizedBox(height: 8),
          const Text('No items found', style: TextStyle(color: AppColors.textHint, fontSize: 12, fontFamily: 'Poppins')),
        ],
      ]),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideY(begin: 0.04, end: 0);
  }

  Widget _loadingState() => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 72, height: 72,
          decoration: const BoxDecoration(color: AppColors.beigeLight, shape: BoxShape.circle),
          child: const Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: AppColors.beige, strokeWidth: 2))),
      const SizedBox(height: 14),
      const Text('Running Vastu Analysis…', style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontFamily: 'Poppins')),
    ]),
  );

  Widget _errorState(Object? err) => Center(
    child: Container(margin: const EdgeInsets.all(22), padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.terracotta.withOpacity(0.2))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.error_outline, color: AppColors.terracotta, size: 32),
        const SizedBox(height: 12),
        const Text('Analysis Failed', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
        const SizedBox(height: 6),
        Text('$err', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: 'Poppins')),
      ]),
    ),
  );
}
