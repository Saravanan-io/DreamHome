import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

class BlueprintEstimationScreen extends StatefulWidget {
  final Map<String, dynamic> projectData;
  const BlueprintEstimationScreen({super.key, required this.projectData});

  @override
  State<BlueprintEstimationScreen> createState() => _BlueprintEstimationScreenState();
}

class _BlueprintEstimationScreenState extends State<BlueprintEstimationScreen> {
  final Map<String, Map<String, dynamic>> _materials = {
    'Cement': {'options': ['UltraTech (Premium)', 'ACC Concrete+', 'Birla Gold'],
      'selected': 'UltraTech (Premium)', 'price_per_unit': 450.0, 'base_price': 450.0, 'unit': 'bag', 'qty_multiplier': 0.45, 'icon': Icons.circle_outlined},
    'Steel': {'options': ['TATA Tiscon SD', 'JSW Neosteel 550D', 'Vizag Steel'],
      'selected': 'TATA Tiscon SD', 'price_per_unit': 78.0, 'base_price': 78.0, 'unit': 'kg', 'qty_multiplier': 4.8, 'icon': Icons.linear_scale},
    'Sand & Aggregate': {'options': ['M-Sand (Double Washed)', 'P-Sand (Plastering)', 'River Sand'],
      'selected': 'M-Sand (Double Washed)', 'price_per_unit': 65.0, 'base_price': 65.0, 'unit': 'cft', 'qty_multiplier': 1.8, 'icon': Icons.grain},
    'Aggregates': {'options': ['20mm Blue Metal', '40mm Blue Metal', 'Granite Chips'],
      'selected': '20mm Blue Metal', 'price_per_unit': 55.0, 'base_price': 55.0, 'unit': 'cft', 'qty_multiplier': 1.4, 'icon': Icons.layers_outlined},
    'Bricks / Blocks': {'options': ['First Class Red Bricks', 'AAC Blocks (Lightweight)', 'Solid Concrete Blocks'],
      'selected': 'First Class Red Bricks', 'price_per_unit': 11.0, 'base_price': 11.0, 'unit': 'pcs', 'qty_multiplier': 24.0, 'icon': Icons.grid_view_outlined},
    'Flooring': {'options': ['Vitrified Tiles (Kajaria)', 'Indian Marble', 'Italian Granite'],
      'selected': 'Vitrified Tiles (Kajaria)', 'price_per_unit': 140.0, 'base_price': 140.0, 'unit': 'sqft', 'qty_multiplier': 1.15, 'icon': Icons.view_quilt_outlined},
    'Electrical': {'options': ['Havells / Finolex (Std)', 'L&T / Legrand (Prem)', 'Anchor (Economy)'],
      'selected': 'Havells / Finolex (Std)', 'price_per_unit': 1200.0, 'base_price': 1200.0, 'unit': 'point', 'qty_multiplier': 0.08, 'icon': Icons.bolt_outlined},
    'Plumbing': {'options': ['Ashirvad CPVC', 'Astral FlowGuard', 'Supreme Pipes'],
      'selected': 'Ashirvad CPVC', 'price_per_unit': 3200.0, 'base_price': 3200.0, 'unit': 'point', 'qty_multiplier': 0.03, 'icon': Icons.water_drop_outlined},
    'Woodwork': {'options': ['Burma Teak Wood', 'Honné Wood', 'Flush Doors (Std)'],
      'selected': 'Burma Teak Wood', 'price_per_unit': 4800.0, 'base_price': 4800.0, 'unit': 'cft', 'qty_multiplier': 0.02, 'icon': Icons.door_front_door_outlined},
    'Painting': {'options': ['Asian Royale (Luxury)', 'Berger Silk', 'Nippon (Std)'],
      'selected': 'Asian Royale (Luxury)', 'price_per_unit': 35.0, 'base_price': 35.0, 'unit': 'sqft', 'qty_multiplier': 3.2, 'icon': Icons.format_paint_outlined},
  };

  // Warm palette for each material
  final List<List<Color>> _matPalette = [
    [AppColors.teal, AppColors.tealSoft],
    [AppColors.slate, AppColors.slateSoft],
    [AppColors.gold, AppColors.goldSoft],
    [AppColors.beige, AppColors.beigeLight],
    [AppColors.terracotta, AppColors.terracottaSoft],
    [AppColors.sage, AppColors.sageSoft],
    [AppColors.gold, AppColors.goldSoft],
    [AppColors.teal, AppColors.tealSoft],
    [AppColors.plum, AppColors.plumSoft],
    [AppColors.sage, AppColors.sageSoft],
  ];

  double _totalArea = 0;

  @override
  void initState() {
    super.initState();
    _totalArea = (widget.projectData['cost_data']?['total_area_sqft'] ?? 1200.0).toDouble();
  }

  double _calculateTotal() {
    double total = 0;
    _materials.forEach((_, data) { total += _totalArea * data['qty_multiplier'] * data['price_per_unit']; });
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final total = _calculateTotal();
    final inLakhs = total / 100000;
    return Container(
      color: AppColors.bg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader().animate().fadeIn(),
            const SizedBox(height: 18),
            _buildTotalCard(total, inLakhs).animate().fadeIn(delay: 100.ms).slideY(begin: 0.04, end: 0),
            const SizedBox(height: 24),
            _sectionLabel('Materials'),
            const SizedBox(height: 12),
            ..._materials.entries.toList().asMap().entries.map((entry) {
              final i = entry.key;
              final mat = entry.value;
              final pal = _matPalette[i % _matPalette.length];
              return _matCard(mat.key, mat.value, pal[0], pal[1], i);
            }),
            const SizedBox(height: 20),
            _buildDisclaimer(),
            const SizedBox(height: 44),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Cost Estimation', style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.3, fontFamily: 'Poppins')),
        const SizedBox(height: 2),
        const Text('Real-time material configuration', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: 'Poppins')),
      ])),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(AppRadius.xxl), border: Border.all(color: AppColors.border),
            boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 6)]),
        child: Text('${_totalArea.toStringAsFixed(0)} sqft', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
      ),
    ]);
  }

  Widget _buildTotalCard(double total, double inLakhs) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppColors.textPrimary, borderRadius: BorderRadius.circular(AppRadius.xl)),
      child: Column(children: [
        Text('ESTIMATED PROJECT TOTAL',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.5, fontFamily: 'Poppins')),
        const SizedBox(height: 10),
        Text('₹${inLakhs.toStringAsFixed(2)} Lakhs',
            style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -1, fontFamily: 'Poppins')),
        const SizedBox(height: 4),
        Text('for ${_totalArea.toStringAsFixed(0)} sq.ft.',
            style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12, fontFamily: 'Poppins')),
        const SizedBox(height: 18),
        Wrap(spacing: 8, runSpacing: 6, alignment: WrapAlignment.center, children: [
          _rangeChip('Basic', total * 0.8),
          _rangeChip('Standard', total),
          _rangeChip('Premium', total * 1.25),
        ]),
      ]),
    );
  }

  Widget _rangeChip(String label, double amount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Column(children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 9, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
        Text('₹${(amount / 100000).toStringAsFixed(1)}L',
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
      ]),
    );
  }

  Widget _matCard(String name, Map<String, dynamic> data, Color accent, Color bgColor, int index) {
    final qty = (_totalArea * data['qty_multiplier']).toStringAsFixed(1);
    final lineTotal = (_totalArea * data['qty_multiplier'] * data['price_per_unit']) / 100000;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 10, offset: Offset(0, 3))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 32, height: 32,
              decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(AppRadius.sm)),
              child: Icon(data['icon'] as IconData, color: accent, size: 16)),
          const SizedBox(width: 10),
          Expanded(child: Text(name, style: TextStyle(color: accent, fontWeight: FontWeight.w700, fontSize: 13, fontFamily: 'Poppins'))),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('₹${lineTotal.toStringAsFixed(2)}L',
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
            Text('$qty ${data['unit']}s', style: const TextStyle(color: AppColors.textHint, fontSize: 10, fontFamily: 'Poppins')),
          ]),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: AppColors.bgSurface, borderRadius: BorderRadius.circular(AppRadius.lg)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: data['selected'],
              dropdownColor: AppColors.bgCard,
              isExpanded: true,
              icon: Icon(Icons.keyboard_arrow_down_rounded, color: accent, size: 18),
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontFamily: 'Poppins'),
              items: (data['options'] as List<String>).map((opt) =>
                  DropdownMenuItem(value: opt, child: Text(opt, style: const TextStyle(color: AppColors.textPrimary, fontFamily: 'Poppins')))).toList(),
              onChanged: (val) {
                setState(() {
                  data['selected'] = val;
                  double bp = data['base_price'];
                  if (val!.contains('TATA') || val.contains('UltraTech') || val.contains('Italian')) {
                    data['price_per_unit'] = bp * 1.2;
                  } else if (val.contains('ACC') || val.contains('JSW') || val.contains('AAC')) data['price_per_unit'] = bp * 1.1;
                  else data['price_per_unit'] = bp;
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text('Unit Rate: ₹${data['price_per_unit'].toStringAsFixed(0)}/${data['unit']}',
            style: const TextStyle(color: AppColors.textHint, fontSize: 11, fontFamily: 'Poppins')),
      ]),
    ).animate().fadeIn(delay: Duration(milliseconds: 170 + index * 42)).slideY(begin: 0.03, end: 0);
  }

  Widget _sectionLabel(String label) {
    return Row(children: [
      Container(width: 3, height: 15,
          decoration: BoxDecoration(color: AppColors.beige, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text(label, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
    ]);
  }

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.beigeLight, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: const Row(children: [
        Icon(Icons.verified_outlined, color: AppColors.beigeDeep, size: 14),
        SizedBox(width: 9),
        Expanded(child: Text(
          'Estimates based on current Indian market standards. Actual costs may vary by location.',
          style: TextStyle(color: AppColors.beigeDeep, fontSize: 11, height: 1.5, fontFamily: 'Poppins'),
        )),
      ]),
    );
  }
}
