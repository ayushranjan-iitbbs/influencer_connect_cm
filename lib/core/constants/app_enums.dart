enum UserRole { creator, business, agency }

extension UserRoleX on UserRole {
  String get label => switch (this) {
        UserRole.creator => 'Creator',
        UserRole.business => 'Business',
        UserRole.agency => 'Agency',
      };
  String get id => name;
  static UserRole fromId(String? v) =>
      UserRole.values.firstWhere((e) => e.name == v, orElse: () => UserRole.creator);
}

enum CampaignType { paid, barter }

enum InPassTier { none, lite, pro }
