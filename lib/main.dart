import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/config/app_config.dart';
import 'core/constants/app_enums.dart';
import 'providers/providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Show a readable error screen instead of a silent crash if a widget throws.
  ErrorWidget.builder = (details) => Material(
        color: const Color(0xFFFFF5F5),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: SingleChildScrollView(
              child: Text('Something went wrong:\n\n${details.exception}',
                  style:
                      const TextStyle(color: Color(0xFFB00020), fontSize: 13)),
            ),
          ),
        ),
      );

  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: Colors.transparent,
  ));

  // Firebase — never let init errors hard-crash the launch.
  // TODO: Add real google-services.json from Firebase Console
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } catch (e, st) {
    debugPrint('Firebase.initializeApp failed: $e\n$st');
  }

  // Restore persisted session — resilient to a missing/stale plugin.
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (e, st) {
    debugPrint(
        'SharedPreferences unavailable (session will not persist): $e\n$st');
  }
  final savedUid = prefs?.getString('uid');
  final savedAdminRoleName = prefs?.getString(adminRoleOverridePrefsKey);
  final savedAdminRole = UserRole.values.cast<UserRole?>().firstWhere(
      (role) => role?.name == savedAdminRoleName,
      orElse: () => null);

  if (savedUid != null) {
    try {
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
    } on FirebaseAuthException catch (e, st) {
      if (e.code != 'admin-restricted-operation') {
        debugPrint('Anonymous Firebase sign-in failed: $e\n$st');
      }
    } catch (e, st) {
      debugPrint('Anonymous Firebase sign-in failed: $e\n$st');
    }
  }

  runApp(ProviderScope(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      sessionUidProvider.overrideWith((ref) => savedUid),
      adminRoleOverrideProvider.overrideWith((ref) => savedAdminRole),
    ],
    child: const InfluencerConnectApp(),
  ));
}

class InfluencerConnectApp extends ConsumerWidget {
  const InfluencerConnectApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler:
              MediaQuery.of(context).textScaler.clamp(maxScaleFactor: 1.15),
        ),
        child: child!,
      ),
    );
  }
}
