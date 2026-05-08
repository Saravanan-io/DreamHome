import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class UploadScreen extends StatefulWidget {
  final void Function(Map<String, dynamic> project)? onProjectLoaded;
  const UploadScreen({super.key, this.onProjectLoaded});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  String _loadingMessage = 'Analyzing floor plan…';
  XFile? _groundFile;
  XFile? _firstFloorFile;
  int _selectedFloors = 1;
  late AnimationController _pulseController;

  final List<String> _messages = [
    '📷  Step 1: Processing image with Gemini Vision…',
    '🧠  Step 2: Extracting rooms, walls & doors…',
    '🏗️  Step 3: Building your 3D model…',
    '🏠  Step 4: Generating elevation views…',
    '🧿  Step 5: Running Vastu analysis…',
    '💰  Step 6: Calculating cost estimate…',
    '✅  Saving your project…',
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _pick(bool isGround) async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (f != null) {
      setState(() => isGround ? _groundFile = f : _firstFloorFile = f);
      // Auto-trigger generation once required files are picked
      if (_canGenerate) _generate();
    }
  }

  void _remove(bool isGround) =>
      setState(() => isGround ? _groundFile = null : _firstFloorFile = null);

  Future<void> _generate() async {
    if (_groundFile == null) return;
    setState(() { _isLoading = true; _loadingMessage = _messages[0]; });
    int idx = 1;
    final timer = Stream.periodic(const Duration(seconds: 4)).listen((_) {
      if (mounted && _isLoading) {
        setState(() => _loadingMessage = _messages[idx++ % _messages.length]);
      }
    });
    try {
      final first = _selectedFloors == 2 ? _firstFloorFile : null;
      final res = await _apiService.uploadPlan(_groundFile!, first, 'My Project');
      timer.cancel();
      if (mounted) widget.onProjectLoaded?.call(res['project'] as Map<String, dynamic>);
    } catch (e) {
      timer.cancel();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: AppColors.terracotta));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool get _canGenerate => _groundFile != null && (_selectedFloors == 1 || _firstFloorFile != null);

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(child: _buildLoadingCard());
    }

    return Container(
      color: Colors.transparent,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHero(),
              const SizedBox(height: 32),
              _buildFloorSelector(),
              const SizedBox(height: 32),
              _buildUploadSection(),
              const SizedBox(height: 32),
              _buildHowItWorks(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Image.asset('assets/viewer/modern_box_elevation_design_1777547723799.png', fit: BoxFit.cover, alignment: Alignment.centerRight),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                gradient: LinearGradient(
                  colors: [AppColors.bgSurface, AppColors.bgSurface.withOpacity(0.95), AppColors.bgSurface.withOpacity(0.1), Colors.transparent],
                  stops: const [0.0, 0.45, 0.7, 1.0],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.xxl),
                    border: Border.all(color: AppColors.border, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.auto_awesome, color: AppColors.goldAccent, size: 14),
                      SizedBox(width: 8),
                      Text('AI Architecture', style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 38, fontWeight: FontWeight.w800, height: 1.2, letterSpacing: -1, fontFamily: 'Poppins'),
                    children: [
                      TextSpan(text: 'Turn your floor plan\ninto a '),
                      TextSpan(text: '3D masterpiece', style: TextStyle(color: AppColors.goldAccent)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: 380,
                  child: Text(
                    'Upload any hand-drawn or digital floor plan.\nAI instantly generates a 3D model, Vastu\nreport, structural analysis, and cost estimate.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.6, fontFamily: 'Poppins'),
                  ),
                ),
                const SizedBox(height: 36),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _heroChip('3D Model', Icons.view_in_ar_outlined),
                    _heroChip('Vastu', Icons.self_improvement_outlined),
                    _heroChip('Cost Est.', Icons.calculate_outlined),
                    _heroChip('Structural', Icons.foundation_outlined),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.02, end: 0);
  }

  Widget _heroChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textPrimary),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
        ],
      ),
    );
  }

  Widget _buildFloorSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Number of Floors', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            border: Border.all(color: AppColors.border),
            boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Row(
            children: [
              _floorTab(1, 'Single Floor', 'G+0', Icons.home_work_outlined),
              _floorTab(2, 'Double Floor', 'G+1', Icons.domain),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _floorTab(int floors, String label, String sub, IconData icon) {
    final sel = _selectedFloors == floors;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() { _selectedFloors = floors; if (floors == 1) _firstFloorFile = null; }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: sel ? AppColors.beigeGrad : null,
            color: sel ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: sel ? Colors.white : AppColors.textPrimary),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: sel ? Colors.white : AppColors.textPrimary, fontFamily: 'Poppins')),
              const SizedBox(width: 8),
              Text(sub, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: sel ? Colors.white70 : AppColors.textHint, fontFamily: 'Poppins')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Floor Plans', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
        const SizedBox(height: 14),
        _uploadCard(title: 'Ground Floor Plan', hint: 'Required', file: _groundFile, isGround: true).animate().fadeIn(delay: 140.ms),
        if (_selectedFloors == 2) ...[
          const SizedBox(height: 16),
          _uploadCard(title: 'First Floor Plan', hint: 'Optional', file: _firstFloorFile, isGround: false).animate().fadeIn(duration: 300.ms).slideY(begin: 0.04, end: 0),
        ],
        const SizedBox(height: 12),
        const Text('PNG or JPG  ·  Max 10 MB', style: TextStyle(color: AppColors.textHint, fontSize: 12, fontWeight: FontWeight.w500, fontFamily: 'Poppins')),
      ],
    );
  }

  Widget _uploadCard({required String title, required String hint, required XFile? file, required bool isGround}) {
    final hasFile = file != null;
    return GestureDetector(
      onTap: _isLoading ? null : () => _pick(isGround),
      child: CustomPaint(
        painter: hasFile ? null : _DashedBorderPainter(color: const Color(0xFFD4D4D8), radius: AppRadius.lg),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: hasFile ? Border.all(color: AppColors.beige, width: 1.5) : null,
          ),
          child: hasFile ? _fileRow(file, isGround) : _emptySlot(title, hint),
        ),
      ),
    );
  }

  Widget _emptySlot(String title, String hint) {
    return Row(
      children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(color: AppColors.beigeLight, borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.drive_folder_upload_outlined, color: AppColors.textPrimary, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(hint, style: const TextStyle(color: AppColors.textHint, fontSize: 13, fontWeight: FontWeight.w500, fontFamily: 'Poppins')),
                const Text('  ·  Tap to select', style: TextStyle(color: AppColors.textHint, fontSize: 13, fontFamily: 'Poppins')),
              ],
            ),
          ]),
        ),
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: AppColors.beigeLight, shape: BoxShape.circle),
          child: const Icon(Icons.add_rounded, color: AppColors.textPrimary, size: 20),
        ),
      ],
    );
  }

  Widget _fileRow(XFile file, bool isGround) {
    final name = file.name.length > 30 ? '${file.name.substring(0, 27)}…' : file.name;
    return Row(
      children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(color: AppColors.sageSoft, borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.check_circle_outline_rounded, color: AppColors.sage, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
            const SizedBox(height: 4),
            Row(children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.sage, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              const Text('Ready', style: TextStyle(color: AppColors.sage, fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
            ]),
          ]),
        ),
        GestureDetector(
          onTap: () => _remove(isGround),
          child: Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: AppColors.terracottaSoft, shape: BoxShape.circle),
            child: const Icon(Icons.close_rounded, color: AppColors.terracotta, size: 18),
          ),
        ),
      ],
    );
  }

  Widget _buildHowItWorks() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('How It Works', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _stepItem(1, Icons.image_outlined, 'Select your\nfloor plan image')),
                    const Padding(padding: EdgeInsets.only(top: 20), child: Icon(Icons.chevron_right_rounded, color: AppColors.border, size: 24)),
                    Expanded(child: _stepItem(2, Icons.psychology_outlined, 'AI extracts\nrooms & structure')),
                    const Padding(padding: EdgeInsets.only(top: 20), child: Icon(Icons.chevron_right_rounded, color: AppColors.border, size: 24)),
                    Expanded(child: _stepItem(3, Icons.view_in_ar_rounded, 'Get 3D model +\nfull reports')),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Image.asset('assets/viewer/modern_box_elevation_design_1777547723799.png', height: 120, fit: BoxFit.cover, alignment: Alignment.center),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _stepItem(int num, IconData icon, String text) {
    return Column(
      children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(icon, color: AppColors.textPrimary, size: 28),
              Positioned(
                bottom: -8,
                child: Container(
                  width: 20, height: 20,
                  decoration: const BoxDecoration(color: AppColors.beige, shape: BoxShape.circle),
                  child: Center(child: Text('$num', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, fontFamily: 'Poppins'))),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500, fontFamily: 'Poppins', height: 1.3)),
      ],
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.beige.withOpacity(0.5), width: 1.5),
        boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 20)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
        SizedBox(
          height: 80,
          child: Stack(alignment: Alignment.center, children: [
            AnimatedBuilder(
              animation: _pulseController,
              builder: (_, _) => Container(
                width: 80 + _pulseController.value * 30,
                height: 80 + _pulseController.value * 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.beige.withOpacity(0.1 + _pulseController.value * 0.05),
                ),
              ),
            ),
            Container(
              width: 64, height: 64,
              decoration: const BoxDecoration(color: AppColors.textPrimary, shape: BoxShape.circle),
              child: const Icon(Icons.auto_awesome, color: AppColors.beige, size: 28),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        Text(_loadingMessage, textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
        const SizedBox(height: 8),
        const Text('This may take a few seconds…',
            style: TextStyle(color: AppColors.textHint, fontSize: 14, fontFamily: 'Poppins')),
        const SizedBox(height: 32),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: const LinearProgressIndicator(
            backgroundColor: Color(0xFFF4F4F5),
            valueColor: AlwaysStoppedAnimation(AppColors.beige),
            minHeight: 4,
          ),
        ),
      ]),
    ).animate().fadeIn();
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    final path = Path()..addRRect(rrect);

    const dashWidth = 8.0;
    const dashSpace = 6.0;
    double distance = 0.0;
    
    for (final metric in path.computeMetrics()) {
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dashWidth), paint);
        distance += dashWidth + dashSpace;
      }
      distance = 0.0;
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => oldDelegate.color != color || oldDelegate.radius != radius;
}
