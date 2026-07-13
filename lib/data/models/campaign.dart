import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_enums.dart';

class Campaign {
  final String id;
  final String brandName;
  final String brandLogo;
  final String coverImage;
  final String title;
  final String description;
  final CampaignType type;
  final int payout;            // ₹ for paid campaigns
  final bool freeProduct;
  final bool inPassRequired;   // the yellow "inPass required" tape
  final int minFollowers;
  final double minEngagement;
  final List<String> deliverables; // e.g. ["2 Reels"]
  final String location;       // "PAN India"
  final DateTime createdAt;
  final String ownerUid;

  Campaign({
    required this.id,
    required this.brandName,
    this.brandLogo = '',
    this.coverImage = '',
    required this.title,
    this.description = '',
    this.type = CampaignType.paid,
    this.payout = 0,
    this.freeProduct = false,
    this.inPassRequired = true,
    this.minFollowers = 1000,
    this.minEngagement = 0,
    this.deliverables = const [],
    this.location = 'PAN India',
    this.ownerUid = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Campaign.fromMap(String id, Map<String, dynamic> m) => Campaign(
        id: id,
        brandName: m['brandName'] ?? '',
        brandLogo: m['brandLogo'] ?? '',
        coverImage: m['coverImage'] ?? '',
        title: m['title'] ?? '',
        description: m['description'] ?? '',
        type: m['type'] == 'barter' ? CampaignType.barter : CampaignType.paid,
        payout: (m['payout'] ?? 0) as int,
        freeProduct: m['freeProduct'] ?? false,
        inPassRequired: m['inPassRequired'] ?? true,
        minFollowers: (m['minFollowers'] ?? 1000) as int,
        minEngagement: (m['minEngagement'] ?? 0).toDouble(),
        deliverables: List<String>.from(m['deliverables'] ?? const []),
        location: m['location'] ?? 'PAN India',
        ownerUid: m['ownerUid'] ?? '',
        createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
        'brandName': brandName,
        'brandLogo': brandLogo,
        'coverImage': coverImage,
        'title': title,
        'description': description,
        'type': type == CampaignType.barter ? 'barter' : 'paid',
        'payout': payout,
        'freeProduct': freeProduct,
        'inPassRequired': inPassRequired,
        'minFollowers': minFollowers,
        'minEngagement': minEngagement,
        'deliverables': deliverables,
        'location': location,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
