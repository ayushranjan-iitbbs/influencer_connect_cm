import 'package:cloud_firestore/cloud_firestore.dart';

/// A creator applying to a campaign. Carries a snapshot of the creator's
/// profile so the brand can evaluate without extra reads.
class Application {
  final String id;
  final String campaignId;
  final String campaignTitle;
  final String ownerUid;        // brand who posted the campaign
  final String creatorUid;
  final Map<String, dynamic> creator; // snapshot
  final String status;          // applied | shortlisted | connected | rejected
  final String note;
  final DateTime appliedAt;

  Application({
    required this.id,
    required this.campaignId,
    required this.campaignTitle,
    required this.ownerUid,
    required this.creatorUid,
    required this.creator,
    this.status = 'applied',
    this.note = '',
    DateTime? appliedAt,
  }) : appliedAt = appliedAt ?? DateTime.now();

  factory Application.fromMap(String id, Map<String, dynamic> m) => Application(
        id: id,
        campaignId: m['campaignId'] ?? '',
        campaignTitle: m['campaignTitle'] ?? '',
        ownerUid: m['ownerUid'] ?? '',
        creatorUid: m['creatorUid'] ?? '',
        creator: Map<String, dynamic>.from(m['creator'] ?? {}),
        status: m['status'] ?? 'applied',
        note: m['note'] ?? '',
        appliedAt: (m['appliedAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
        'campaignId': campaignId,
        'campaignTitle': campaignTitle,
        'ownerUid': ownerUid,
        'creatorUid': creatorUid,
        'creator': creator,
        'status': status,
        'note': note,
        'appliedAt': Timestamp.fromDate(appliedAt),
      };
}

/// A confirmed "Let's work" link between a brand and a creator.
class Connection {
  final String id;
  final String ownerUid;    // brand
  final String creatorUid;
  final String campaignId;
  final String campaignTitle;
  final Map<String, dynamic> creator;
  final Map<String, dynamic> brand;
  final DateTime createdAt;

  Connection({
    required this.id,
    required this.ownerUid,
    required this.creatorUid,
    required this.campaignId,
    required this.campaignTitle,
    required this.creator,
    required this.brand,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Connection.fromMap(String id, Map<String, dynamic> m) => Connection(
        id: id,
        ownerUid: m['ownerUid'] ?? '',
        creatorUid: m['creatorUid'] ?? '',
        campaignId: m['campaignId'] ?? '',
        campaignTitle: m['campaignTitle'] ?? '',
        creator: Map<String, dynamic>.from(m['creator'] ?? {}),
        brand: Map<String, dynamic>.from(m['brand'] ?? {}),
        createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
        'ownerUid': ownerUid,
        'creatorUid': creatorUid,
        'campaignId': campaignId,
        'campaignTitle': campaignTitle,
        'creator': creator,
        'brand': brand,
        'members': [ownerUid, creatorUid],
        'createdAt': Timestamp.fromDate(createdAt),
      };
}