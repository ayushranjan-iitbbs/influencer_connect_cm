import 'package:cloud_firestore/cloud_firestore.dart';

/// Auto-DM automation rule (comment keyword -> DM). Stored per user under
/// users/{uid}/autoDmRules.
class AutoDmRule {
  final String id;
  final bool enabled;
  final String triggerKeyword; // e.g. "LINK"
  final String postId;         // optional specific media id, '' = any
  final String dmMessage;
  final String publicReply;    // optional auto-comment reply
  final DateTime createdAt;

  AutoDmRule({
    required this.id,
    this.enabled = true,
    this.triggerKeyword = '',
    this.postId = '',
    this.dmMessage = '',
    this.publicReply = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory AutoDmRule.fromMap(String id, Map<String, dynamic> m) => AutoDmRule(
        id: id,
        enabled: m['enabled'] ?? true,
        triggerKeyword: m['triggerKeyword'] ?? '',
        postId: m['postId'] ?? '',
        dmMessage: m['dmMessage'] ?? '',
        publicReply: m['publicReply'] ?? '',
        createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
        'enabled': enabled,
        'triggerKeyword': triggerKeyword,
        'postId': postId,
        'dmMessage': dmMessage,
        'publicReply': publicReply,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}