import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_enums.dart';

/// One-time seeder so the app shows REAL Firestore content (campaigns, tips,
/// audio, inPass plans) that you fully control — not hardcoded UI dummies.
/// Call SeedService(db).seedAll() once from a debug button, or run the
/// standalone script in /scripts. Safe to re-run (uses fixed doc IDs).
class SeedService {
  SeedService(this._db);
  final FirebaseFirestore _db;

  Future<void> seedAll() async {
    await _seedCampaigns();
    await _seedTips();
    await _seedAudio();
    await _seedInPass();
  }

  Future<void> _seedCampaigns() async {
    final batch = _db.batch();
    final data = [
      {
        'brandName': 'Groww', 'title': 'Groww Per Click Campaign',
        'type': 'paid', 'payout': 5000, 'freeProduct': false,
        'inPassRequired': true, 'minFollowers': 1000, 'minEngagement': 0.5,
        'deliverables': ['1 Reel'], 'location': 'PAN India',
        'description': 'Promote the Groww app and earn per qualified click.',
      },
      {
        'brandName': 'French Trendz', 'title': 'French Trendz Apparel',
        'type': 'barter', 'payout': 600, 'freeProduct': true,
        'inPassRequired': true, 'minFollowers': 1000, 'minEngagement': 1.0,
        'deliverables': ['2 Reels'], 'location': 'PAN India',
      },
      {
        'brandName': 'Dell Secure', 'title': 'Secure Your Assets',
        'type': 'paid', 'payout': 500, 'freeProduct': false,
        'inPassRequired': true, 'minFollowers': 1000, 'minEngagement': 0.5,
        'deliverables': ['1 Story'], 'location': 'PAN India',
      },
      {
        'brandName': 'Reducarb', 'title': 'Reducarb Promotion',
        'type': 'barter', 'payout': 2000, 'freeProduct': true,
        'inPassRequired': true, 'minFollowers': 1000, 'minEngagement': 1.0,
        'deliverables': ['2 Reels'], 'location': 'PAN India',
        'description': 'Zanvel Prescription wellness — free product + payout.',
      },
    ];
    for (var i = 0; i < data.length; i++) {
      final ref = _db.collection('campaigns').doc('seed_camp_$i');
      batch.set(ref, {...data[i], 'createdAt': FieldValue.serverTimestamp()});
    }
    await batch.commit();
  }

  Future<void> _seedTips() async {
    final tips = [
      {'title': 'Why Are Reels Skipped?', 'section': 'tips'},
      {'title': 'Gifting Product But No Content?', 'section': 'tips'},
      {'title': 'Choose Brand For Your Niche', 'section': 'tips'},
      {'title': 'The Ignored Comments That Kill Engagement', 'section': 'inhacks'},
      {'title': 'Power Of Post Analysis', 'section': 'inhacks'},
      {'title': 'The Ignored Post Timing That Hurts Reach', 'section': 'inhacks'},
    ];
    final batch = _db.batch();
    for (var i = 0; i < tips.length; i++) {
      batch.set(_db.collection('tips').doc('seed_tip_$i'),
          {...tips[i], 'thumbnail': '', 'videoUrl': ''});
    }
    await batch.commit();
  }

  Future<void> _seedAudio() async {
    final audio = ['Boom Shaka', 'Prende La Fiesta', 'Bairi'];
    final batch = _db.batch();
    for (var i = 0; i < audio.length; i++) {
      batch.set(_db.collection('trending_audio').doc('seed_audio_$i'),
          {'title': audio[i], 'cover': ''});
    }
    await batch.commit();
  }

  Future<void> seedInPassOnly() => _seedInPass();

  Future<void> _seedInPass() async {
    await _db.collection('inpass_plans').doc('lite').set({
      'tier': 'lite', 'title': 'Lite', 'price': 0, 'period': 'month',
      'highlights': ['Lesser Views', 'Slower follower growth'],
      'features': [
        {'label': 'Basic Auto-DMs', 'included': true, 'tag': 'Safest'},
        {'label': 'AI Studio (limited tokens)', 'included': true},
        {'label': 'My Influence', 'included': true},
        {'label': 'Only Barter Campaigns', 'subLabel': 'Minimum 1K followers & 50% ER', 'included': true},
        {'label': 'No Paid Campaigns', 'included': false},
        {'label': 'No Auto-Dms Pro', 'included': false},
        {'label': 'No access to upcoming features', 'included': false},
      ],
    });
    await _db.collection('inpass_plans').doc('pro').set({
      'tier': 'pro', 'title': 'Pro', 'price': 1999, 'period': 'year',
      'strikePrice': 5988, 'badge': 'Best Value',
      'highlights': ['More followers', 'More engagement'],
      'features': [
        {'label': 'Auto-Dms Pro', 'included': true, 'tag': 'Safest'},
        {'label': 'AI Studio', 'included': true},
        {'label': 'My Influence', 'included': true},
        {'label': 'Priority Support', 'included': true},
        {'label': 'All upcoming features', 'included': true},
        {'label': 'Paid & Barter Campaigns', 'subLabel': 'Minimum 1K followers', 'included': true},
      ],
    });
  }
}
