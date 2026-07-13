import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../core/constants/app_enums.dart';
import '../data/services/auth_service.dart';
import '../data/services/firestore_service.dart';
import '../data/services/msg91_service.dart';
import '../data/services/seed_service.dart';
import '../data/services/meta_service.dart';
import '../data/models/app_user.dart';
import '../data/models/campaign.dart';
import '../data/models/content_models.dart';
import '../data/models/inpass_plan.dart';
import '../data/models/wallet_transaction.dart';
import '../data/models/hero_banner.dart';
import '../data/models/application.dart';
import '../data/models/auto_dm_rule.dart';

// ---- Infra ----
final dioProvider = Provider<Dio>((_) => Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    )));
final firestoreProvider =
    Provider<FirebaseFirestore>((_) => FirebaseFirestore.instance);
final firebaseAuthProvider =
    Provider<FirebaseAuth>((_) => FirebaseAuth.instance);

/// Overridden in main() with the loaded instance. Nullable so the app still
/// runs even if SharedPreferences fails to initialise (session just won't persist).
final sharedPrefsProvider = Provider<SharedPreferences?>((_) => null);

// ---- Services ----
final msg91Provider =
    Provider<Msg91Service>((ref) => Msg91Service(ref.read(dioProvider)));
final authServiceProvider = Provider<AuthService>((ref) =>
    AuthService(ref.read(firestoreProvider), ref.read(firebaseAuthProvider)));
final firestoreServiceProvider = Provider<FirestoreService>(
    (ref) => FirestoreService(ref.read(firestoreProvider)));
final seedServiceProvider =
    Provider<SeedService>((ref) => SeedService(ref.read(firestoreProvider)));
final metaServiceProvider =
    Provider<MetaService>((ref) => MetaService(ref.read(dioProvider)));

// ---- Session (persisted) ----
/// The signed-in user's uid. Initial value is overridden in main() from prefs
/// so a logged-in user stays logged in across restarts.
final sessionUidProvider = StateProvider<String?>((_) => null);

const adminRoleOverridePrefsKey = 'admin_role_override';

/// Admins can log in through any role entry point. When they do, keep the
/// selected role for the current session instead of forcing the stored profile
/// role back onto the UI.
final adminRoleOverrideProvider = StateProvider<UserRole?>((_) => null);

final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(sessionUidProvider);
  if (uid == null) return Stream.value(null);
  final adminRoleOverride = ref.watch(adminRoleOverrideProvider);
  return ref.read(authServiceProvider).watchUser(uid).map((user) {
    if (user == null || adminRoleOverride == null) return user;
    final mobile = user.mobile.isNotEmpty
        ? user.mobile
        : (uid.startsWith('u_') ? uid.substring(2) : '');
    if (!AppConfig.adminPhones.contains(mobile)) return user;
    return user.copyWith(role: adminRoleOverride);
  });
});

final currentRoleProvider = Provider<UserRole>((ref) {
  final adminRoleOverride = ref.watch(adminRoleOverrideProvider);
  if (adminRoleOverride != null) return adminRoleOverride;
  return ref.watch(currentUserProvider).valueOrNull?.role ?? UserRole.creator;
});

final userByUidProvider = StreamProvider.family<AppUser?, String>((ref, uid) {
  if (uid.trim().isEmpty) return Stream.value(null);
  return ref.read(authServiceProvider).watchUser(uid);
});

/// True when the logged-in number is an admin phone.
final isAdminProvider = Provider<bool>((ref) {
  final uid = ref.watch(sessionUidProvider);
  final mobile = ref.watch(currentUserProvider).valueOrNull?.mobile ??
      (uid != null && uid.startsWith('u_') ? uid.substring(2) : '');
  return AppConfig.adminPhones.contains(mobile);
});

// ---- Content streams ----
final campaignsProvider = StreamProvider.family<List<Campaign>, String?>(
    (ref, type) => ref.read(firestoreServiceProvider).campaigns(type: type));

final myCampaignsProvider = StreamProvider<List<Campaign>>((ref) {
  final uid = ref.watch(sessionUidProvider);
  if (uid == null) return Stream.value([]);
  return ref.read(firestoreServiceProvider).campaignsByOwner(uid);
});

final activeWorthProvider = StreamProvider<num>(
    (ref) => ref.read(firestoreServiceProvider).activeCampaignWorth());

final tipsProvider = StreamProvider.family<List<Tip>, String>(
    (ref, section) => ref.read(firestoreServiceProvider).tips(section));

final trendingAudioProvider = StreamProvider<List<AudioTrack>>(
    (ref) => ref.read(firestoreServiceProvider).trendingAudio());

final heroBannersProvider = StreamProvider<List<HeroBanner>>(
    (ref) => ref.read(firestoreServiceProvider).heroBanners());
final allHeroBannersProvider = StreamProvider<List<HeroBanner>>(
    (ref) => ref.read(firestoreServiceProvider).allHeroBanners());

final uiConfigProvider = StreamProvider<UiConfig>(
    (ref) => ref.read(firestoreServiceProvider).uiConfig());

final promoBannerProvider = StreamProvider<PromoBanner?>(
    (ref) => ref.read(firestoreServiceProvider).promoBanner());

final tutorialVideoProvider = StreamProvider<Map<String, dynamic>?>(
    (ref) => ref.read(firestoreServiceProvider).tutorialVideo());

final notificationsProvider = StreamProvider<List<Map<String, dynamic>>>(
    (ref) => ref.read(firestoreServiceProvider).notifications());

final inPassPlansProvider = StreamProvider<List<InPassPlan>>(
    (ref) => ref.read(firestoreServiceProvider).inPassPlans());

final purchasesProvider = StreamProvider<List<Map<String, dynamic>>>(
    (ref) => ref.read(firestoreServiceProvider).purchases());

// ---- Marketplace: applications / connections / creators / auto-dm ----
final applicationsForOwnerProvider = StreamProvider<List<Application>>((ref) {
  final uid = ref.watch(sessionUidProvider);
  if (uid == null) return Stream.value([]);
  return ref.read(firestoreServiceProvider).applicationsForOwner(uid);
});

final applicationsForCampaignProvider =
    StreamProvider.family<List<Application>, String>((ref, campaignId) =>
        ref.read(firestoreServiceProvider).applicationsForCampaign(campaignId));

final connectionsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final uid = ref.watch(sessionUidProvider);
  if (uid == null) return Stream.value([]);
  return ref.read(firestoreServiceProvider).connectionsForUser(uid);
});

final connectionMessagesProvider =
    StreamProvider.family<List<Map<String, dynamic>>, String>((ref,
            connectionId) =>
        ref.read(firestoreServiceProvider).messagesForConnection(connectionId));

final creatorsProvider =
    StreamProvider.family<List<Map<String, dynamic>>, String?>(
        (ref, category) =>
            ref.read(firestoreServiceProvider).creators(category: category));

final autoDmRulesProvider = StreamProvider<List<AutoDmRule>>((ref) {
  final uid = ref.watch(sessionUidProvider);
  if (uid == null) return Stream.value([]);
  return ref.read(firestoreServiceProvider).autoDmRules(uid);
});

final transactionsProvider =
    StreamProvider.family<List<WalletTransaction>, String>((ref, status) {
  final uid = ref.watch(sessionUidProvider);
  if (uid == null) return Stream.value([]);
  return ref.read(firestoreServiceProvider).transactions(uid, status);
});

final referralsProvider =
    StreamProvider.family<List<Referral>, String>((ref, status) {
  final uid = ref.watch(sessionUidProvider);
  if (uid == null) return Stream.value([]);
  return ref.read(firestoreServiceProvider).referrals(uid, status);
});

final campaignHistoryProvider = StreamProvider<List<Campaign>>((ref) {
  final uid = ref.watch(sessionUidProvider);
  if (uid == null) return Stream.value([]);
  return ref.read(firestoreServiceProvider).campaignHistory(uid);
});

final appliedCampaignsProvider = StreamProvider.family<List<Campaign>, String>(
    (ref, uid) => ref.read(firestoreServiceProvider).appliedCampaigns(uid));

final selectedCampaignsProvider = StreamProvider.family<List<Campaign>, String>(
    (ref, uid) => ref.read(firestoreServiceProvider).selectedCampaigns(uid));

final appliedCampaignIdsProvider = StreamProvider.family<Set<String>, String>(
    (ref, uid) => ref.read(firestoreServiceProvider).appliedCampaignIds(uid));

final notificationReadIdsProvider = StreamProvider.family<Set<String>, String>(
    (ref, uid) => ref.read(firestoreServiceProvider).notificationReadIds(uid));

final pendingApplicationsProvider =
    StreamProvider.family<List<Map<String, dynamic>>, String>((ref, uid) =>
        ref.read(firestoreServiceProvider).pendingApplications(uid));

final bookmarkedCampaignsProvider =
    StreamProvider.family<List<Campaign>, String>((ref, uid) =>
        ref.read(firestoreServiceProvider).bookmarkedCampaigns(uid));
