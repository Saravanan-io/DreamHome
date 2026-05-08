import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import '../theme/app_theme.dart';
import 'upload_screen.dart';
import 'viewer_screen.dart';
import 'vastu_screen.dart';
import 'blueprint_estimation_screen.dart';
import 'structural_screen.dart';
import 'elevation_screen.dart';
import 'download_screen.dart';

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem(this.icon, this.label);
}

const _navItems = [
  _NavItem(Icons.home_outlined,             'Home Map'),
  _NavItem(Icons.view_in_ar_outlined,       '3D View'),
  _NavItem(Icons.self_improvement_outlined, 'Vastu'),
  _NavItem(Icons.calculate_outlined,        'Estimation'),
  _NavItem(Icons.foundation_outlined,       'Structural'),
  _NavItem(Icons.architecture_outlined,     'Elevation'),
  _NavItem(Icons.download_outlined,         'Download'),
];

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _selectedIndex = 0;
  Map<String, dynamic>? _projectData;

  void _onProjectLoaded(Map<String, dynamic> project) {
    setState(() { _projectData = project; _selectedIndex = 1; });
  }

  Widget _buildBody(int index) {
    switch (index) {
      case 0: return UploadScreen(onProjectLoaded: _onProjectLoaded);
      case 1: return _projectData != null
          ? ViewerScreen(projectData: _projectData!, onNavigateToVastu: () => setState(() => _selectedIndex = 2))
          : _EmptyState(icon: Icons.view_in_ar_outlined, title: '3D View', subtitle: 'Upload a floor plan to generate your 3D model.');
      case 2: return _projectData != null
          ? VastuScreen(projectData: _projectData!)
          : _EmptyState(icon: Icons.self_improvement_outlined, title: 'Vastu Report', subtitle: 'Generate a project to view Vastu analysis.');
      case 3: return _projectData != null
          ? BlueprintEstimationScreen(projectData: _projectData!)
          : _EmptyState(icon: Icons.calculate_outlined, title: 'Estimation', subtitle: 'Generate a project to view cost estimate.');
      case 4: return _projectData != null
          ? StructuralScreen(projectData: _projectData!)
          : _EmptyState(icon: Icons.foundation_outlined, title: 'Structural Report', subtitle: 'Generate a project to view structural analysis.');
      case 5: return _projectData != null
          ? ElevationScreen(projectData: _projectData!)
          : _EmptyState(icon: Icons.architecture_outlined, title: 'Elevation', subtitle: 'Generate a project to view elevation design.');
      case 6: return _projectData != null
          ? DownloadScreen(projectData: _projectData!)
          : _EmptyState(icon: Icons.download_outlined, title: 'Download Report', subtitle: 'Generate a project to download your report.');
      default: return const SizedBox.shrink();
    }
  }

  Widget? _buildNextButton() {
    // Only show the Next button from the 3D View (index 1) up to Elevation (index 5)
    if (_selectedIndex < 1 || _selectedIndex >= 6 || _projectData == null) {
      return null;
    }
    
    final nextScreenName = _navItems[_selectedIndex + 1].label;
    
    return PointerInterceptor(
      child: FloatingActionButton.extended(
        backgroundColor: AppColors.beigeDeep,
        foregroundColor: Colors.white,
        elevation: 8,
        onPressed: () {
          setState(() {
            _selectedIndex++;
          });
        },
        label: Text('Move to $nextScreenName', style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, letterSpacing: 0.5)),
        icon: const Icon(Icons.arrow_forward_rounded, size: 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth >= 700;

    if (isWide) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        floatingActionButton: _buildNextButton(),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              PointerInterceptor(
                child: _Sidebar(
                  selectedIndex: _selectedIndex,
                  onTap: (i) => setState(() => _selectedIndex = i),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.border.withOpacity(0.5)),
                    boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 24, offset: Offset(0, 8))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
                        child: SlideTransition(
                          position: Tween<Offset>(begin: const Offset(0.012, 0), end: Offset.zero)
                              .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
                          child: child,
                        ),
                      ),
                      child: KeyedSubtree(key: ValueKey(_selectedIndex), child: _buildBody(_selectedIndex)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgCard,
      floatingActionButton: _buildNextButton(),
      drawer: PointerInterceptor(
        child: Drawer(
          backgroundColor: AppColors.bg,
          child: SafeArea(
            child: _Sidebar(
              selectedIndex: _selectedIndex,
              onTap: (i) {
                Navigator.pop(context);
                Future.delayed(const Duration(milliseconds: 100), () {
                  if (mounted) setState(() => _selectedIndex = i);
                });
              },
            ),
          ),
        ),
      ),
      appBar: _MobileAppBar(title: _navItems[_selectedIndex].label),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: child,
        ),
        child: KeyedSubtree(key: ValueKey(_selectedIndex), child: _buildBody(_selectedIndex)),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  const _Sidebar({required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: Colors.transparent,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10, top: 12),
            child: Row(
              children: [
                Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFF151515),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(child: Icon(Icons.maps_home_work_rounded, color: Colors.white, size: 22)),
                ),
                const SizedBox(width: 14),
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(text: 'Plan', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 26, fontFamily: 'Poppins', letterSpacing: -0.5)),
                      TextSpan(text: 'X', style: TextStyle(color: AppColors.beige, fontWeight: FontWeight.w600, fontSize: 26, fontFamily: 'Poppins', letterSpacing: -0.5)),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 380.ms),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.transparent,
                border: Border.all(color: AppColors.border, width: 1.5),
                borderRadius: BorderRadius.circular(AppRadius.xxl),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.auto_awesome, color: AppColors.beige, size: 14),
                  SizedBox(width: 6),
                  Text('AI Powered', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 36),
          Padding(
            padding: const EdgeInsets.only(left: 10, bottom: 12),
            child: Text('MENU', style: TextStyle(color: AppColors.textHint, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5, fontFamily: 'Poppins')),
          ).animate().fadeIn(delay: 150.ms),
          ...List.generate(_navItems.length, (i) {
            final item = _navItems[i];
            final active = i == selectedIndex;
            return _SidebarItem(
              icon: item.icon, label: item.label,
              isActive: active, onTap: () => onTap(i), delay: 200 + i * 30,
            );
          }),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.diamondGrad,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border.withOpacity(0.5)),
              boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 10, offset: Offset(0, 4))],
            ),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 6, offset: Offset(0, 2))],
                  ),
                  child: const Icon(Icons.diamond_outlined, color: AppColors.beige, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('PlanX v1.0', style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
                      const SizedBox(height: 2),
                      const Text('AI Architecture Suite', style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontFamily: 'Poppins')),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 500.ms),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final int delay;

  const _SidebarItem({
    required this.icon, required this.label,
    required this.isActive, required this.onTap, required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            gradient: isActive ? AppColors.beigeGrad : null,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: isActive ? AppColors.textPrimary : AppColors.textSecondary),
              const SizedBox(width: 16),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
                  fontFamily: 'Poppins',
                ),
              ),
              if (isActive) ...[
                const Spacer(),
                Container(width: 4, height: 4, decoration: const BoxDecoration(color: AppColors.textPrimary, shape: BoxShape.circle)),
              ],
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: -0.04, end: 0);
  }
}

class _MobileAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const _MobileAppBar({required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgCard,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Scaffold.of(context).openDrawer(),
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Icon(Icons.menu_rounded, color: AppColors.textPrimary, size: 20),
                ),
              ),
              const SizedBox(width: 16),
              Row(
                children: [
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(color: const Color(0xFF151515), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.maps_home_work_rounded, color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: 8),
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(text: 'Plan', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 18, fontFamily: 'Poppins')),
                        TextSpan(text: 'X', style: TextStyle(color: AppColors.beige, fontWeight: FontWeight.w700, fontSize: 18, fontFamily: 'Poppins')),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(color: AppColors.bgSurface, borderRadius: BorderRadius.circular(AppRadius.xxl)),
                child: Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _EmptyState({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgCard,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90, height: 90,
              decoration: const BoxDecoration(
                color: AppColors.bgSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.beige, size: 36),
            ),
            const SizedBox(height: 24),
            Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w700, fontFamily: 'Poppins', letterSpacing: -0.3)),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.6, fontFamily: 'Poppins')),
            ),
          ],
        ).animate().fadeIn(duration: 420.ms).scale(begin: const Offset(0.94, 0.94), end: const Offset(1, 1), curve: Curves.easeOut),
      ),
    );
  }
}
