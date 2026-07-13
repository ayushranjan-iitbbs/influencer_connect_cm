import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_enums.dart';

class AppUser {
  final String uid;
  final String mobile;
  final String name;
  final String gender;
  final String location;
  final DateTime? dob;
  final String email;
  final String bio;
  final String category;
  final String photoUrl;
  final UserRole role;
  final InPassTier inPassTier;

  // ---- Creator (Meta Graph) metrics ----
  final int followers;
  final double engagementRate;
  final int avgReach;
  final int avgLikes;
  final int mediaCount;
  final String? igUserId;      // linked Instagram business account id / username
  final bool igConnected;      // true once Meta OAuth linked
  final DateTime? igSyncedAt;  // last insights sync

  // ---- Business / Agency profile ----
  final String businessName;
  final String businessCategory;
  final String website;
  final String gstNumber;
  final bool verified;         // business/agency verification status

  final String referralCode;
  final double walletBalance;
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.mobile,
    this.name = '',
    this.gender = '',
    this.location = '',
    this.dob,
    this.email = '',
    this.bio = '',
    this.category = '',
    this.photoUrl = '',
    this.role = UserRole.creator,
    this.inPassTier = InPassTier.none,
    this.followers = 0,
    this.engagementRate = 0,
    this.avgReach = 0,
    this.avgLikes = 0,
    this.mediaCount = 0,
    this.igUserId,
    this.igConnected = false,
    this.igSyncedAt,
    this.businessName = '',
    this.businessCategory = '',
    this.website = '',
    this.gstNumber = '',
    this.verified = false,
    this.referralCode = '',
    this.walletBalance = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isCreator => role == UserRole.creator;
  bool get isBrand => role == UserRole.business || role == UserRole.agency;
  bool get isPaid => inPassTier != InPassTier.none;
  bool get isProfileComplete =>
      isBrand ? businessName.isNotEmpty : (name.isNotEmpty && category.isNotEmpty);

  factory AppUser.fromMap(String uid, Map<String, dynamic> m) => AppUser(
        uid: uid,
        mobile: m['mobile'] ?? '',
        name: m['name'] ?? '',
        gender: m['gender'] ?? '',
        location: m['location'] ?? '',
        dob: (m['dob'] as Timestamp?)?.toDate(),
        email: m['email'] ?? '',
        bio: m['bio'] ?? '',
        category: m['category'] ?? '',
        photoUrl: m['photoUrl'] ?? '',
        role: UserRoleX.fromId(m['role']),
        inPassTier: InPassTier.values.firstWhere(
            (e) => e.name == m['inPassTier'], orElse: () => InPassTier.none),
        followers: (m['followers'] ?? 0) as int,
        engagementRate: (m['engagementRate'] ?? 0).toDouble(),
        avgReach: (m['avgReach'] ?? 0) as int,
        avgLikes: (m['avgLikes'] ?? 0) as int,
        mediaCount: (m['mediaCount'] ?? 0) as int,
        igUserId: m['igUserId'],
        igConnected: m['igConnected'] ?? false,
        igSyncedAt: (m['igSyncedAt'] as Timestamp?)?.toDate(),
        businessName: m['businessName'] ?? '',
        businessCategory: m['businessCategory'] ?? '',
        website: m['website'] ?? '',
        gstNumber: m['gstNumber'] ?? '',
        verified: m['verified'] ?? false,
        referralCode: m['referralCode'] ?? '',
        walletBalance: (m['walletBalance'] ?? 0).toDouble(),
        createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
        'mobile': mobile,
        'name': name,
        'gender': gender,
        'location': location,
        'dob': dob == null ? null : Timestamp.fromDate(dob!),
        'email': email,
        'bio': bio,
        'category': category,
        'photoUrl': photoUrl,
        'role': role.id,
        'inPassTier': inPassTier.name,
        'followers': followers,
        'engagementRate': engagementRate,
        'avgReach': avgReach,
        'avgLikes': avgLikes,
        'mediaCount': mediaCount,
        'igUserId': igUserId,
        'igConnected': igConnected,
        'igSyncedAt': igSyncedAt == null ? null : Timestamp.fromDate(igSyncedAt!),
        'businessName': businessName,
        'businessCategory': businessCategory,
        'website': website,
        'gstNumber': gstNumber,
        'verified': verified,
        'referralCode': referralCode,
        'walletBalance': walletBalance,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  /// Lightweight snapshot stored on an application so brands can view the
  /// creator's data without extra reads.
  Map<String, dynamic> toSnapshot() => {
        'uid': uid,
        'name': name,
        'photoUrl': photoUrl,
        'category': category,
        'location': location,
        'igUserId': igUserId,
        'followers': followers,
        'engagementRate': engagementRate,
        'avgReach': avgReach,
        'avgLikes': avgLikes,
        'mobile': mobile,
      };

  AppUser copyWith({
    String? name, String? gender, String? location, DateTime? dob, String? email,
    String? bio, String? category, String? photoUrl, UserRole? role, InPassTier? inPassTier,
    double? walletBalance, String? businessName, String? businessCategory,
    String? website, String? gstNumber, bool? verified,
  }) =>
      AppUser(
        uid: uid, mobile: mobile,
        name: name ?? this.name, gender: gender ?? this.gender,
        location: location ?? this.location, dob: dob ?? this.dob,
        email: email ?? this.email, bio: bio ?? this.bio,
        category: category ?? this.category, photoUrl: photoUrl ?? this.photoUrl,
        role: role ?? this.role, inPassTier: inPassTier ?? this.inPassTier,
        followers: followers, engagementRate: engagementRate, avgReach: avgReach,
        avgLikes: avgLikes, mediaCount: mediaCount, igUserId: igUserId,
        igConnected: igConnected, igSyncedAt: igSyncedAt,
        businessName: businessName ?? this.businessName,
        businessCategory: businessCategory ?? this.businessCategory,
        website: website ?? this.website, gstNumber: gstNumber ?? this.gstNumber,
        verified: verified ?? this.verified,
        referralCode: referralCode, walletBalance: walletBalance ?? this.walletBalance,
        createdAt: createdAt,
      );
}
