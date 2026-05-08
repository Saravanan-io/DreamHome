import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import 'viewer_screen.dart';

class StructuralScreen extends StatelessWidget {
  final Map<String, dynamic> projectData;
  const StructuralScreen({super.key, required this.projectData});

  @override
  Widget build(BuildContext context) {
    final modelData = projectData['model_data'] as Map<String, dynamic>? ?? {};
    final ground   = (modelData['floors'] as Map<String, dynamic>?)?['ground'] as Map<String, dynamic>? ?? {};
    final project  = (ground['project'] as Map?) ?? (modelData['project'] as Map?) ?? {};
    final rooms    = (ground['rooms']   as List?) ?? (modelData['rooms'] as List?) ?? [];
    final walls    = (ground['walls']   as List?) ?? [];
    final doors    = (ground['doors']   as List?) ?? [];
    final windows  = (ground['windows'] as List?) ?? [];

    final pw     = project['width']  ?? 30;
    final ph     = project['height'] ?? 40;
    final floors = (modelData['floors'] as Map?)?.length ?? 1;

    final specs = [
      _Spec('Dimensions',    '${pw}ft × ${ph}ft',              Icons.straighten_rounded,        AppColors.teal,        AppColors.tealSoft),
      _Spec('Total Area',    '${(pw * ph).toStringAsFixed(0)} sqft', Icons.square_foot_rounded, AppColors.beige,       AppColors.beigeLight),
      _Spec('Floors',        '$floors floor${floors > 1 ? "s" : ""}', Icons.layers_rounded,     AppColors.plum,        AppColors.plumSoft),
      _Spec('Rooms',         '${rooms.length}',                Icons.meeting_room_outlined,      AppColors.gold,        AppColors.goldSoft),
      _Spec('Wall Segments', '${walls.length}',                Icons.grid_on,                    AppColors.slate,       AppColors.slateSoft),
      _Spec('Doors',         '${doors.length}',                Icons.door_front_door_outlined,   AppColors.terracotta,  AppColors.terracottaSoft),
      _Spec('Windows',       '${windows.length}',              Icons.window_rounded,             AppColors.sage,        AppColors.sageSoft),
      _Spec('Wall Height',   '10 ft',                          Icons.height_rounded,             AppColors.teal,        AppColors.tealSoft),
      _Spec('Slab Thick.',   '0.5 ft',                         Icons.horizontal_rule_rounded,    AppColors.beige,       AppColors.beigeLight),
    ];

    return Container(
      color: AppColors.bg,
      child: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.40,
            child: ViewerScreen(projectData: projectData, isStructural: true),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 22),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader().animate().fadeIn(),
            const SizedBox(height: 22),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10, mainAxisSpacing: 10,
              childAspectRatio: 1.15,
              children: specs.asMap().entries.map((e) =>
                  _SpecCard(label: e.value.label, value: e.value.value, icon: e.value.icon,
                      accent: e.value.accent, bgColor: e.value.bgColor, delay: 100 + e.key * 38)).toList(),
            ),
            const SizedBox(height: 28),
            _buildRoomTable(rooms),
            const SizedBox(height: 44),
          ],
        ),
      ),
    ),
    ],
    ),
    );
  }

  Widget _buildHeader() {
    return Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Structural Report',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.3, fontFamily: 'Poppins')),
        const SizedBox(height: 2),
        const Text('Extracted from your floor plan',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: 'Poppins')),
      ])),
    ]);
  }

  Widget _buildRoomTable(List<dynamic> rooms) {
    final accents = [AppColors.teal, AppColors.beige, AppColors.plum, AppColors.gold, AppColors.terracotta, AppColors.sage];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 3, height: 15,
            decoration: BoxDecoration(color: AppColors.beige, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        const Text('Room Schedule',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
        const Spacer(),
        if (rooms.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.beigeLight, borderRadius: BorderRadius.circular(AppRadius.xxl)),
            child: Text('${rooms.length} rooms',
                style: const TextStyle(color: AppColors.beigeDeep, fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
          ),
      ]).animate().fadeIn(delay: 280.ms),
      const SizedBox(height: 12),
      if (rooms.isEmpty)
        Container(width: double.infinity, padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(AppRadius.lg), border: Border.all(color: AppColors.border)),
          child: const Center(child: Text('No room data available', style: TextStyle(color: AppColors.textHint, fontFamily: 'Poppins'))))
      else
        Container(
          decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(AppRadius.lg), border: Border.all(color: AppColors.border),
              boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 12, offset: Offset(0, 3))]),
          child: Column(children: [
            // Table header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              decoration: BoxDecoration(color: AppColors.bgSurface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
              child: const Row(children: [
                Expanded(flex: 3, child: Text('Room', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w700, fontFamily: 'Poppins'))),
                Expanded(child: Text('W', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'Poppins'), textAlign: TextAlign.center)),
                Expanded(child: Text('H', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'Poppins'), textAlign: TextAlign.center)),
                Expanded(child: Text('Area', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'Poppins'), textAlign: TextAlign.right)),
              ]),
            ),
            Divider(color: AppColors.border, height: 1),
            ...rooms.asMap().entries.map((e) {
              final r = e.value as Map<String, dynamic>;
              final w = (r['width'] as num?)?.toDouble() ?? 0;
              final h = (r['height'] as num?)?.toDouble() ?? 0;
              final dot = accents[e.key % accents.length];
              return Column(children: [
                Container(
                  color: e.key % 2 == 0 ? Colors.transparent : AppColors.bgSurface.withOpacity(0.4),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    Expanded(flex: 3, child: Row(children: [
                      Container(width: 6, height: 6, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(r['name'] ?? 'Room',
                          style: const TextStyle(color: AppColors.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w500, fontFamily: 'Poppins'))),
                    ])),
                    Expanded(child: Text("${w.toStringAsFixed(1)}'",
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: 'Poppins'), textAlign: TextAlign.center)),
                    Expanded(child: Text("${h.toStringAsFixed(1)}'",
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: 'Poppins'), textAlign: TextAlign.center)),
                    Expanded(child: Text('${(w * h).toStringAsFixed(0)} ft²',
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Poppins'), textAlign: TextAlign.right)),
                  ]),
                ),
                if (e.key < rooms.length - 1) Divider(color: AppColors.divider, height: 1, indent: 16),
              ]);
            }),
          ]),
        ).animate().fadeIn(delay: 300.ms),
    ]);
  }
}

class _Spec {
  final String label, value;
  final IconData icon;
  final Color accent, bgColor;
  const _Spec(this.label, this.value, this.icon, this.accent, this.bgColor);
}

class _SpecCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color accent, bgColor;
  final int delay;
  const _SpecCard({required this.label, required this.value, required this.icon, required this.accent, required this.bgColor, required this.delay});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 8)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Container(width: 30, height: 30,
            decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(AppRadius.xs)),
            child: Icon(icon, color: accent, size: 15)),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
          const SizedBox(height: 1),
          Text(label, style: const TextStyle(color: AppColors.textHint, fontSize: 9, height: 1.3, fontFamily: 'Poppins')),
        ]),
      ]),
    ).animate()
        .fadeIn(delay: Duration(milliseconds: delay))
        .scale(begin: const Offset(0.92, 0.92), end: const Offset(1, 1), curve: Curves.easeOut);
  }
}
