import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/auth_controller.dart';
import '../../providers/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(isAdminProvider);
    return Scaffold(
      appBar: AppBar(leading: const BackButton(),
          title: Text('Settings', style: AppText.h2.copyWith(color: AppColors.primary))),
      body: SafeArea(
        child: Column(children: [
          _tile(Icons.person_outline, 'Account', () => context.push('/edit-profile')),
          if (isAdmin) _tile(Icons.admin_panel_settings, 'Admin Panel', () => context.push('/admin')),
          _tile(Icons.help_outline, 'Help', () {}),
          _tile(Icons.info_outline, 'About', () {}),
          _tile(Icons.logout, 'Logout', () async {
            await ref.read(authControllerProvider.notifier).logout();
            if (context.mounted) context.go('/role');
          }),
          const Spacer(),
          const Padding(padding: EdgeInsets.all(20),
              child: Text('Version 1.0.0', style: TextStyle(color: AppColors.textMuted))),
        ]),
      ),
    );
  }

  Widget _tile(IconData i, String t, VoidCallback onTap) => Column(children: [
        ListTile(leading: Icon(i, color: AppColors.textDark),
            title: Text(t, style: const TextStyle(fontSize: 18)),
            trailing: const Icon(Icons.chevron_right), onTap: onTap),
        const Divider(height: 1, indent: 16, endIndent: 16),
      ]);
}
