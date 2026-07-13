import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_enums.dart';
import '../../providers/providers.dart';
import '../home/home_screen.dart';
import '../explore/explore_screen.dart';
import '../tools/tools_screen.dart';
import '../profile/profile_screen.dart';
import '../campaigns/campaigns_list_screen.dart';
import '../business/business_home_screen.dart';
import '../business/business_verify_screen.dart';

class MainShell extends ConsumerStatefulWidget {
  final int initialTab;
  const MainShell({super.key, this.initialTab = 0});
  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(currentRoleProvider);
    final isBrand = role == UserRole.business || role == UserRole.agency;

    // Business / Agency: only Dashboard + Profile (verification screen).
    final tabs = isBrand
        ? <(_NavItem, Widget)>[
            (const _NavItem(Icons.dashboard_rounded, 'Dashboard'), const BusinessHomeScreen()),
            (const _NavItem(Icons.person_outline, 'Profile'), const BusinessVerifyScreen(embedded: true)),
          ]
        : <(_NavItem, Widget)>[
            (const _NavItem(Icons.home_filled, 'Home'), const HomeScreen()),
            (const _NavItem(Icons.campaign_rounded, 'Campaigns'), const CampaignsListScreen()),
            (const _NavItem(Icons.search, 'Explore'), const ExploreScreen()),
            (const _NavItem(Icons.widgets_outlined, 'inTools'), const ToolsScreen()),
            (const _NavItem(Icons.person_outline, 'Profile'), const ProfileScreen()),
          ];

    final safeIndex = _tab.clamp(0, tabs.length - 1);

    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOut,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.015), end: Offset.zero).animate(anim),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey('$isBrand-$safeIndex'), child: tabs[safeIndex].$2),
      ),
      bottomNavigationBar: _NavBar(
        items: tabs.map((t) => t.$1).toList(),
        current: safeIndex,
        onTap: (i) => setState(() => _tab = i),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem(this.icon, this.label);
}

class _NavBar extends StatelessWidget {
  final List<_NavItem> items;
  final int current;
  final ValueChanged<int> onTap;
  const _NavBar({required this.items, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, (safeBottom > 0 ? safeBottom : 12) + 4),
      child: Container(
        height: 66,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(36),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withOpacity(0.35), blurRadius: 24, offset: const Offset(0, 10)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedScale(
                    scale: current == i ? 1.0 : 0.92,
                    duration: const Duration(milliseconds: 200),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(items[i].icon,
                              color: current == i ? Colors.white : Colors.white60, size: 24),
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: TextStyle(
                              color: current == i ? Colors.white : Colors.transparent,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                            child: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(items[i].label)),
                          ),
                        ]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}