import 'package:cloud_firestore/cloud_firestore.dart';

class HeroBanner {
  final String id;
  final String image; // network url
  final String title;
  final String subtitle;
  final String? deeplink; // optional route to open
  final int order;
  final bool active;
  HeroBanner({
    required this.id,
    this.image = '',
    this.title = '',
    this.subtitle = '',
    this.deeplink,
    this.order = 0,
    this.active = true,
  });
  factory HeroBanner.fromMap(String id, Map<String, dynamic> m) => HeroBanner(
        id: id,
        image: m['image'] ?? '',
        title: m['title'] ?? '',
        subtitle: m['subtitle'] ?? '',
        deeplink: m['deeplink'],
        order: (m['order'] ?? 0) as int,
        active: m['active'] ?? true,
      );
  Map<String, dynamic> toMap() => {
        'image': image,
        'title': title,
        'subtitle': subtitle,
        'deeplink': deeplink,
        'order': order,
        'active': active,
      };
}

/// Background images for the Automate DM / Check Influence / Refer & Earn cards.
class UiConfig {
  final String autoDmBg;
  final String influenceBg;
  final String referBg;
  const UiConfig(
      {this.autoDmBg = '', this.influenceBg = '', this.referBg = ''});
  factory UiConfig.fromMap(Map<String, dynamic>? m) => UiConfig(
        autoDmBg: m?['autoDmBg'] ?? '',
        influenceBg: m?['influenceBg'] ?? '',
        referBg: m?['referBg'] ?? '',
      );
  Map<String, dynamic> toMap() =>
      {'autoDmBg': autoDmBg, 'influenceBg': influenceBg, 'referBg': referBg};
}

/// Promotional banner: displays on home for non-paid users, offers upgrade upsell.
class PromoBanner {
  final String id;
  final String image;
  final bool active;
  PromoBanner({
    required this.id,
    this.image = '',
    this.active = true,
  });
  factory PromoBanner.fromMap(String id, Map<String, dynamic> m) => PromoBanner(
        id: id,
        image: m['image'] ?? '',
        active: m['active'] ?? true,
      );
  Map<String, dynamic> toMap() => {'image': image, 'active': active};
}
