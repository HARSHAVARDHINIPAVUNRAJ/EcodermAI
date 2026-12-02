import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/constants/app_routes.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/environment/screens/environment_screen.dart';
import '../features/skin_analysis/screens/skin_analysis_screen.dart';
import '../features/reports/screens/reports_screen.dart';
import '../features/settings/screens/settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _fabAnimController;
  late Animation<double> _fabScaleAnim;

  final List<_NavItem> _items = const [
    _NavItem(icon: Icons.home_rounded, activeIcon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.air_outlined, activeIcon: Icons.air_rounded, label: 'Environment'),
    _NavItem(icon: Icons.document_scanner_outlined, activeIcon: Icons.document_scanner_rounded, label: 'Scan', isScan: true),
    _NavItem(icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart_rounded, label: 'Reports'),
    _NavItem(icon: Icons.settings_outlined, activeIcon: Icons.settings_rounded, label: 'Settings'),
  ];

  // Keep pages alive
  final List<Widget> _pages = const [
    DashboardScreen(),
    EnvironmentScreen(),
    SkinAnalysisScreen(),   // placeholder, FAB opens this
    ReportsScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _fabAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabScaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabAnimController, curve: Curves.elasticOut),
    );
    // Delay FAB entry
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _fabAnimController.forward();
    });
  }

  @override
  void dispose() {
    _fabAnimController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    // Index 2 = Scan (FAB) — navigate to dedicated screen
    if (index == 2) {
      Navigator.pushNamed(context, AppRoutes.skinAnalysis);
      return;
    }
    setState(() => _currentIndex = index);
  }

  // Map tab index to page index (skip index 2 which is the FAB)
  int get _pageIndex {
    if (_currentIndex < 2) return _currentIndex;
    if (_currentIndex > 2) return _currentIndex - 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _pageIndex,
        children: [
          const DashboardScreen(),
          const EnvironmentScreen(),
          const ReportsScreen(),
          const SettingsScreen(),
        ],
      ),

      // ── Bottom Navigation ─────────────────────────────────────────────────
      bottomNavigationBar: _buildBottomNav(isDark),

      // ── Scan FAB ──────────────────────────────────────────────────────────
      floatingActionButton: ScaleTransition(
        scale: _fabScaleAnim,
        child: _ScanFAB(
          onTap: () => Navigator.pushNamed(context, AppRoutes.skinAnalysis),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildBottomNav(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 68,
          child: Row(
            children: _items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;

              // Centre slot for FAB
              if (item.isScan) {
                return const Expanded(child: SizedBox());
              }

              final isActive = _currentIndex == index;

              return Expanded(
                child: GestureDetector(
                  onTap: () => _onTabTapped(index),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: isActive ? 40 : 0,
                          height: isActive ? 4 : 0,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Icon(
                          isActive ? item.activeIcon : item.icon,
                          size: 24,
                          color: isActive
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          style: AppTextStyles.navLabel.copyWith(
                            color: isActive
                                ? AppColors.primary
                                : (isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight),
                            fontWeight: isActive
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ── Scan FAB ──────────────────────────────────────────────────────────────────
class _ScanFAB extends StatelessWidget {
  final VoidCallback onTap;

  const _ScanFAB({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.45),
              blurRadius: 16,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.document_scanner_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isScan;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.isScan = false,
  });
}
