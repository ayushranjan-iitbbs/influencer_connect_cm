import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/campaign.dart';
import '../../core/constants/app_enums.dart';
import '../models/content_models.dart';
import '../models/inpass_plan.dart';
import '../models/wallet_transaction.dart';
import '../models/hero_banner.dart';
import '../models/application.dart';
import '../models/auto_dm_rule.dart';

/// Live reads + admin writes. No hardcoded UI dummies — everything streams
/// from collections you manage in the Admin panel.
class FirestoreService {
  FirestoreService(this._db);
  final FirebaseFirestore _db;

  // ---------------- Campaigns ----------------
  Stream<List<Campaign>> campaigns({String? type}) {
    // Order server-side, filter by type client-side => no composite index needed.
    return _db
        .collection('campaigns')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) {
      var list = s.docs.map((d) => Campaign.fromMap(d.id, d.data())).toList();
      if (type != null) {
        list = list
            .where((c) =>
                (c.type == CampaignType.paid ? 'paid' : 'barter') == type)
            .toList();
      }
      return list;
    });
  }

  Stream<num> activeCampaignWorth() =>
      _db.collection('campaigns').snapshots().map((s) => s.docs
          .fold<num>(0, (sum, d) => sum + ((d.data()['payout'] ?? 0) as num)));

  /// Creator applies to a campaign. Writes:
  ///  - users/{uid}/appliedCampaigns/{campaignId}  (for the creator's history)
  ///  - applications/{ownerUid}_{campaignId}_{uid} (for the brand to review, with snapshot)
  Future<void> applyToCampaign({
    required String creatorUid,
    required String campaignId,
    required String campaignTitle,
    required String ownerUid,
    required Map<String, dynamic> creatorSnapshot,
    String note = '',
  }) async {
    await _db
        .collection('users')
        .doc(creatorUid)
        .collection('appliedCampaigns')
        .doc(campaignId)
        .set({
      'campaignId': campaignId,
      'campaignTitle': campaignTitle,
      'appliedAt': FieldValue.serverTimestamp(),
      'status': 'applied',
    });
    final appId = '${ownerUid}_${campaignId}_$creatorUid';
    await _db.collection('applications').doc(appId).set(
          Application(
            id: appId,
            campaignId: campaignId,
            campaignTitle: campaignTitle,
            ownerUid: ownerUid,
            creatorUid: creatorUid,
            creator: creatorSnapshot,
            note: note,
          ).toMap(),
        );
  }

  Future<bool> hasApplied(String creatorUid, String campaignId) async {
    final d = await _db
        .collection('users')
        .doc(creatorUid)
        .collection('appliedCampaigns')
        .doc(campaignId)
        .get();
    return d.exists;
  }

  // ---------------- Applications (brand side) ----------------
  Stream<List<Application>> applicationsForOwner(String ownerUid) => _db
          .collection('applications')
          .where('ownerUid', isEqualTo: ownerUid)
          .snapshots()
          .map((s) {
        final list =
            s.docs.map((d) => Application.fromMap(d.id, d.data())).toList();
        list.sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
        return list;
      });

  Stream<List<Application>> applicationsForCampaign(String campaignId) => _db
      .collection('applications')
      .where('campaignId', isEqualTo: campaignId)
      .snapshots()
      .map((s) =>
          s.docs.map((d) => Application.fromMap(d.id, d.data())).toList());

  Future<void> setApplicationStatus(String appId, String status) =>
      _db.collection('applications').doc(appId).update({'status': status});

  Future<void> decideApplication({
    required Application app,
    required String status,
    Map<String, dynamic>? brandSnapshot,
  }) async {
    final batch = _db.batch();
    batch
        .update(_db.collection('applications').doc(app.id), {'status': status});

    final creatorAppliedRef = _db
        .collection('users')
        .doc(app.creatorUid)
        .collection('appliedCampaigns')
        .doc(app.campaignId);
    batch.set(
        creatorAppliedRef,
        {
          'campaignId': app.campaignId,
          'campaignTitle': app.campaignTitle,
          'status': status,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true));

    if (status == 'selected' && brandSnapshot != null) {
      final connRef = _db
          .collection('connections')
          .doc('${app.ownerUid}_${app.creatorUid}_${app.campaignId}');
      batch.set(
          connRef,
          {
            'ownerUid': app.ownerUid,
            'creatorUid': app.creatorUid,
            'campaignId': app.campaignId,
            'campaignTitle': app.campaignTitle,
            'creator': app.creator,
            'brand': brandSnapshot,
            'members': [app.ownerUid, app.creatorUid],
            'status': 'selected',
            'createdAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true));
    }

    await batch.commit();
  }

  // ---------------- Connections ("Let's work") ----------------
  Future<void> createConnection({
    required String ownerUid,
    required String creatorUid,
    required String campaignId,
    required String campaignTitle,
    required Map<String, dynamic> creator,
    required Map<String, dynamic> brand,
    String? applicationId,
  }) async {
    final id = '${ownerUid}_${creatorUid}_$campaignId';
    await _db.collection('connections').doc(id).set({
      'ownerUid': ownerUid,
      'creatorUid': creatorUid,
      'campaignId': campaignId,
      'campaignTitle': campaignTitle,
      'creator': creator,
      'brand': brand,
      'members': [ownerUid, creatorUid],
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (applicationId != null) {
      await _db
          .collection('applications')
          .doc(applicationId)
          .update({'status': 'connected'});
    }
  }

  Stream<List<Map<String, dynamic>>> connectionsForUser(String uid) => _db
          .collection('connections')
          .where('members', arrayContains: uid)
          .snapshots()
          .map((s) {
        final list = s.docs.map((d) => {'id': d.id, ...d.data()}).toList();
        list.sort((a, b) => ((b['createdAt'] as Timestamp?)
                    ?.millisecondsSinceEpoch ??
                0)
            .compareTo(
                (a['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0));
        return list;
      });

  Stream<List<Map<String, dynamic>>> messagesForConnection(
          String connectionId) =>
      _db
          .collection('connections')
          .doc(connectionId)
          .collection('messages')
          .snapshots()
          .map((s) {
        final list = s.docs.map((d) => {'id': d.id, ...d.data()}).toList();
        list.sort((a, b) => ((a['createdAt'] as Timestamp?)
                    ?.millisecondsSinceEpoch ??
                0)
            .compareTo(
                (b['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0));
        return list;
      });

  Future<void> sendConnectionMessage({
    required String connectionId,
    required String senderUid,
    required String senderName,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await _db
        .collection('connections')
        .doc(connectionId)
        .collection('messages')
        .add({
      'senderUid': senderUid,
      'senderName': senderName,
      'text': trimmed,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _db.collection('connections').doc(connectionId).set({
      'lastMessage': trimmed,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastMessageBy': senderUid,
    }, SetOptions(merge: true));
  }

  // ---------------- Creators directory (brand hiring) ----------------
  Stream<List<Map<String, dynamic>>> creators({String? category}) => _db
          .collection('users')
          .where('role', isEqualTo: 'creator')
          .snapshots()
          .map((s) {
        var list = s.docs.map((d) => {'uid': d.id, ...d.data()}).toList();
        if (category != null && category.isNotEmpty) {
          list = list.where((u) => (u['category'] ?? '') == category).toList();
        }
        return list;
      });

  // ---------------- Business/Agency verification ----------------
  Future<void> saveBusinessProfile(String uid, Map<String, dynamic> data) =>
      _db.collection('users').doc(uid).set(data, SetOptions(merge: true));

  // ---------------- Meta metrics (creator insights) ----------------
  Future<void> saveMetaMetrics(String uid, Map<String, dynamic> metrics) =>
      _db.collection('users').doc(uid).set(metrics, SetOptions(merge: true));

  // ---------------- Auto-DM rules ----------------
  Stream<List<AutoDmRule>> autoDmRules(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('autoDmRules')
      .snapshots()
      .map((s) =>
          s.docs.map((d) => AutoDmRule.fromMap(d.id, d.data())).toList());

  Future<void> saveAutoDmRule(String uid, AutoDmRule rule) => rule.id.isEmpty
      ? _db
          .collection('users')
          .doc(uid)
          .collection('autoDmRules')
          .add(rule.toMap())
      : _db
          .collection('users')
          .doc(uid)
          .collection('autoDmRules')
          .doc(rule.id)
          .set(rule.toMap());

  Future<void> deleteAutoDmRule(String uid, String id) => _db
      .collection('users')
      .doc(uid)
      .collection('autoDmRules')
      .doc(id)
      .delete();

  Future<DocumentReference> postCampaign(Campaign c, String ownerUid) =>
      _db.collection('campaigns').add({...c.toMap(), 'ownerUid': ownerUid});

  Stream<List<Campaign>> campaignsByOwner(String uid) => _db
      .collection('campaigns')
      .where('ownerUid', isEqualTo: uid)
      .snapshots()
      .map((s) => s.docs.map((d) => Campaign.fromMap(d.id, d.data())).toList());

  Stream<List<Campaign>> campaignHistory(String uid) => _db
          .collection('users')
          .doc(uid)
          .collection('appliedCampaigns')
          .orderBy('appliedAt', descending: true)
          .snapshots()
          .asyncMap((s) async {
        final out = <Campaign>[];
        for (final d in s.docs) {
          final c = await _db.collection('campaigns').doc(d.id).get();
          if (c.exists) out.add(Campaign.fromMap(c.id, c.data()!));
        }
        return out;
      });

  /// Campaigns the user has applied to (applied from explore screen)
  Stream<List<Campaign>> appliedCampaigns(String uid) => _db
          .collection('users')
          .doc(uid)
          .collection('appliedCampaigns')
          .orderBy('appliedAt', descending: true)
          .snapshots()
          .asyncMap((s) async {
        final out = <Campaign>[];
        for (final d in s.docs) {
          final status = (d.data()['status'] ?? '').toString();
          if (status != 'applied' && status != 'pending') continue;
          final c = await _db.collection('campaigns').doc(d.id).get();
          if (c.exists) out.add(Campaign.fromMap(c.id, c.data()!));
        }
        return out;
      });

  Stream<List<Campaign>> selectedCampaigns(String uid) => _db
          .collection('users')
          .doc(uid)
          .collection('appliedCampaigns')
          .orderBy('appliedAt', descending: true)
          .snapshots()
          .asyncMap((s) async {
        final out = <Campaign>[];
        for (final d in s.docs) {
          final status = (d.data()['status'] ?? '').toString();
          if (status != 'selected' && status != 'connected') continue;
          final c = await _db.collection('campaigns').doc(d.id).get();
          if (c.exists) out.add(Campaign.fromMap(c.id, c.data()!));
        }
        return out;
      });

  Stream<Set<String>> appliedCampaignIds(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('appliedCampaigns')
      .snapshots()
      .map((s) => s.docs.map((d) => d.id).toSet());

  /// Applications with pending response (all applied campaigns are pending by default)
  Stream<List<Map<String, dynamic>>> pendingApplications(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('appliedCampaigns')
      .orderBy('appliedAt', descending: true)
      .snapshots()
      .map((s) => s.docs
          .map((d) => d.data())
          .where((d) => (d['status'] ?? '').toString() == 'pending')
          .toList());

  /// Campaigns bookmarked (saved) by the user
  Stream<List<Campaign>> bookmarkedCampaigns(String uid) => _db
          .collection('users')
          .doc(uid)
          .collection('bookmarks')
          .snapshots()
          .asyncMap((s) async {
        final out = <Campaign>[];
        for (final d in s.docs) {
          final c = await _db.collection('campaigns').doc(d.id).get();
          if (c.exists) out.add(Campaign.fromMap(c.id, c.data()!));
        }
        return out;
      });

  // ---------------- Content ----------------
  Stream<List<Tip>> tips(String section) => _db
      .collection('tips')
      .where('section', isEqualTo: section)
      .snapshots()
      .map((s) => s.docs.map((d) => Tip.fromMap(d.id, d.data())).toList());

  Stream<List<AudioTrack>> trendingAudio() =>
      _db.collection('trending_audio').snapshots().map((s) =>
          s.docs.map((d) => AudioTrack.fromMap(d.id, d.data())).toList());

  // ---------------- Hero banners ----------------
  Stream<List<HeroBanner>> heroBanners() => _db
          .collection('hero_banners')
          .where('active', isEqualTo: true)
          .snapshots()
          .map((s) {
        final list =
            s.docs.map((d) => HeroBanner.fromMap(d.id, d.data())).toList();
        list.sort((a, b) => a.order.compareTo(b.order));
        return list;
      });

  Stream<List<HeroBanner>> allHeroBanners() =>
      _db.collection('hero_banners').snapshots().map((s) =>
          s.docs.map((d) => HeroBanner.fromMap(d.id, d.data())).toList());

  // ---------------- UI config (card backgrounds) ----------------
  Stream<UiConfig> uiConfig() => _db
      .collection('ui_config')
      .doc('cards')
      .snapshots()
      .map((d) => UiConfig.fromMap(d.data()));

  Future<void> saveUiConfig(UiConfig c) => _db
      .collection('ui_config')
      .doc('cards')
      .set(c.toMap(), SetOptions(merge: true));

  // ---------------- Promo banner ----------------
  Stream<PromoBanner?> promoBanner() => _db
      .collection('ui_config')
      .doc('promo_banner')
      .snapshots()
      .map((d) => d.exists ? PromoBanner.fromMap(d.id, d.data() ?? {}) : null);

  Future<void> savePromoBanner(PromoBanner p) => _db
      .collection('ui_config')
      .doc('promo_banner')
      .set(p.toMap(), SetOptions(merge: true));

  // ---------------- Tutorial video ----------------
  Stream<Map<String, dynamic>?> tutorialVideo() => _db
      .collection('ui_config')
      .doc('tutorial_video')
      .snapshots()
      .map((d) => d.exists ? d.data() : null);

  Future<void> saveTutorialVideo(Map<String, dynamic> data) => _db
      .collection('ui_config')
      .doc('tutorial_video')
      .set(data, SetOptions(merge: true));

  // ---------------- Notifications ----------------
  Stream<List<Map<String, dynamic>>> notifications() => _db
      .collection('notifications')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());

  Future<void> publishNotification({
    required String title,
    required String body,
  }) =>
      _db.collection('notifications').add({
        'title': title,
        'body': body,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Stream<Set<String>> notificationReadIds(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('notificationReads')
      .snapshots()
      .map((s) => s.docs.map((d) => d.id).toSet());

  Future<void> markNotificationRead(String uid, String notificationId) => _db
      .collection('users')
      .doc(uid)
      .collection('notificationReads')
      .doc(notificationId)
      .set({'readAt': FieldValue.serverTimestamp()});

  // ---------------- inPass plans ----------------
  Stream<List<InPassPlan>> inPassPlans() =>
      _db.collection('inpass_plans').snapshots().map((s) {
        final list = s.docs.map((d) => InPassPlan.fromMap(d.data())).toList();
        list.sort((a, b) => a.price.compareTo(b.price));
        return list;
      });

  // ---------------- Wallet ----------------
  Stream<List<WalletTransaction>> transactions(String uid, String status) => _db
      .collection('users')
      .doc(uid)
      .collection('transactions')
      .orderBy('date', descending: true)
      .snapshots()
      .map((s) => s.docs
          .map((d) => WalletTransaction.fromMap(d.id, d.data()))
          .where((t) => t.status == status)
          .toList());

  // ---------------- Referrals ----------------
  Stream<List<Referral>> referrals(String uid, String status) => _db
      .collection('users')
      .doc(uid)
      .collection('referrals')
      .snapshots()
      .map((s) => s.docs
          .map((d) => Referral.fromMap(d.id, d.data()))
          .where((r) => r.status == status)
          .toList());

  // ---------------- Reviews / Reels ----------------
  Stream<List<Review>> reviews(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('reviews')
      .snapshots()
      .map((s) => s.docs.map((d) => Review.fromMap(d.id, d.data())).toList());

  Stream<List<String>> reels(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('reels')
      .orderBy('order')
      .snapshots()
      .map((s) =>
          s.docs.map((d) => (d.data()['thumbnail'] ?? '') as String).toList());

  // ---------------- Revenue (Admin) ----------------
  Future<void> recordPurchase(
          {required String uid,
          required String plan,
          required int amount,
          String? paymentId}) =>
      _db.collection('purchases').add({
        'uid': uid,
        'plan': plan,
        'amount': amount,
        'paymentId': paymentId,
        'at': FieldValue.serverTimestamp(),
      });

  Stream<List<Map<String, dynamic>>> purchases() => _db
      .collection('purchases')
      .orderBy('at', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());

  // ---------------- Generic admin CRUD ----------------
  Future<void> addDoc(String col, Map<String, dynamic> data, {String? id}) =>
      id == null
          ? _db.collection(col).add(data)
          : _db.collection(col).doc(id).set(data);
  Future<void> updateDoc(String col, String id, Map<String, dynamic> data) =>
      _db.collection(col).doc(id).update(data);
  Future<void> deleteDoc(String col, String id) =>
      _db.collection(col).doc(id).delete();
}
