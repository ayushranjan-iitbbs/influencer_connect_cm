import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/providers.dart';
import '../../features/onboarding/role_select_screen.dart';
import '../../features/onboarding/login_screen.dart';
import '../../features/onboarding/otp_screen.dart';
import '../../features/onboarding/profile_setup_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/wallet_screen.dart';
import '../../features/profile/refer_earn_screen.dart';
import '../../features/profile/campaign_history_screen.dart';
import '../../features/profile/settings_screen.dart';
import '../../features/inpass/inpass_screen.dart';
import '../../features/tools/tool_pages.dart';
import '../../features/tools/auto_dm_screen.dart';
import '../../features/business/applicants_screen.dart';
import '../../features/business/hire_creators_screen.dart';
import '../../features/business/business_verify_screen.dart';
import '../../features/profile/connections_screen.dart';
import '../../features/admin/admin_panel.dart';
import '../../features/home/tutorial_video_screen.dart';
import '../../features/home/notifications_screen.dart';
import '../../features/home/selected_chats_screen.dart';
import '../constants/app_enums.dart';

/// Smooth fade + subtle slide transition for every route.
CustomTransitionPage<void> _page(Widget child,
    {Offset begin = const Offset(0, 0.03)}) {
  return CustomTransitionPage<void>(
    child: child,
    transitionDuration: const Duration(milliseconds: 360),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondary, child) {
      final curved =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position:
              Tween<Offset>(begin: begin, end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/role',
    redirect: (context, state) {
      final loggedIn = ref.read(sessionUidProvider) != null;
      final loc = state.uri.path;
      final authFlow = ['/role', '/login', '/otp'].contains(loc);
      if (loggedIn && authFlow) return '/home';
      return null;
    },
    routes: [
      GoRoute(
          path: '/role',
          pageBuilder: (_, __) => _page(const RoleSelectScreen())),
      GoRoute(
        path: '/login',
        pageBuilder: (_, s) =>
            _page(LoginScreen(role: s.extra as UserRole? ?? UserRole.creator)),
      ),
      GoRoute(path: '/otp', pageBuilder: (_, __) => _page(const OtpScreen())),
      GoRoute(
          path: '/profile-setup',
          pageBuilder: (_, __) => _page(const ProfileSetupScreen())),
      GoRoute(
          path: '/home',
          pageBuilder: (_, __) => _page(const MainShell(initialTab: 0))),
      GoRoute(
          path: '/campaigns',
          pageBuilder: (_, __) => _page(const MainShell(initialTab: 1))),
      GoRoute(
          path: '/explore',
          pageBuilder: (_, __) => _page(const MainShell(initialTab: 2))),
      GoRoute(
          path: '/tools',
          pageBuilder: (_, __) => _page(const MainShell(initialTab: 3))),
      GoRoute(
          path: '/profile',
          pageBuilder: (_, __) => _page(const MainShell(initialTab: 4))),
      GoRoute(
          path: '/edit-profile',
          pageBuilder: (_, __) => _page(const EditProfileScreen())),
      GoRoute(
          path: '/wallet', pageBuilder: (_, __) => _page(const WalletScreen())),
      GoRoute(
          path: '/refer',
          pageBuilder: (_, __) => _page(const ReferEarnScreen())),
      GoRoute(
          path: '/history',
          pageBuilder: (_, __) => _page(const CampaignHistoryScreen())),
      GoRoute(
          path: '/settings',
          pageBuilder: (_, __) => _page(const SettingsScreen())),
      GoRoute(
          path: '/inpass',
          pageBuilder: (_, __) =>
              _page(const InPassScreen(), begin: const Offset(0, 0.06))),
      GoRoute(
          path: '/tool/auto-dm',
          pageBuilder: (_, __) => _page(const AutoDmScreen())),
      GoRoute(
          path: '/tool/collab-charges',
          pageBuilder: (_, __) => _page(const CollabChargesScreen())),
      GoRoute(
          path: '/tool/invoice',
          pageBuilder: (_, __) => _page(const InvoiceGeneratorScreen())),
      GoRoute(
          path: '/tool/my-influence',
          pageBuilder: (_, __) => _page(const MyInfluenceScreen())),
      GoRoute(
          path: '/tool/ai-studio',
          pageBuilder: (_, __) => _page(const AiStudioScreen())),
      GoRoute(
          path: '/tool/health',
          pageBuilder: (_, __) => _page(const HealthCheckerScreen())),
      GoRoute(
          path: '/tool/recovery',
          pageBuilder: (_, __) => _page(const AccountRecoveryScreen())),
      GoRoute(
          path: '/admin', pageBuilder: (_, __) => _page(const AdminPanel())),
      GoRoute(
          path: '/applicants',
          pageBuilder: (_, __) => _page(const ApplicantsScreen())),
      GoRoute(
          path: '/hire',
          pageBuilder: (_, __) => _page(const HireCreatorsScreen())),
      GoRoute(
          path: '/verify-business',
          pageBuilder: (_, __) => _page(const BusinessVerifyScreen())),
      GoRoute(
          path: '/connections',
          pageBuilder: (_, __) => _page(const ConnectionsScreen())),
      GoRoute(
          path: '/tutorial',
          pageBuilder: (_, __) => _page(const TutorialVideoScreen())),
      GoRoute(
          path: '/notifications',
          pageBuilder: (_, __) => _page(const NotificationsScreen())),
      GoRoute(
          path: '/selected-chats',
          pageBuilder: (_, __) => _page(const SelectedChatsScreen())),
    ],
  );
});
