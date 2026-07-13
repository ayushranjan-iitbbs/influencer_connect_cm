import '../../core/constants/app_enums.dart';

class InPassPlan {
  final InPassTier tier;
  final String title;
  final int price;        // 0 for lite
  final String period;    // 'month' / 'year'
  final int? strikePrice; // shown crossed-out (e.g. 5988)
  final String? badge;    // 'Best Value'
  final List<String> highlights; // pill chips
  final List<PlanFeature> features;

  const InPassPlan({
    required this.tier,
    required this.title,
    required this.price,
    required this.period,
    this.strikePrice,
    this.badge,
    this.highlights = const [],
    this.features = const [],
  });

  factory InPassPlan.fromMap(Map<String, dynamic> m) => InPassPlan(
        tier: m['tier'] == 'pro' ? InPassTier.pro : InPassTier.lite,
        title: m['title'] ?? '',
        price: (m['price'] ?? 0) as int,
        period: m['period'] ?? 'month',
        strikePrice: m['strikePrice'],
        badge: m['badge'],
        highlights: List<String>.from(m['highlights'] ?? const []),
        features: (m['features'] as List? ?? const [])
            .map((e) => PlanFeature.fromMap(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class PlanFeature {
  final String label;
  final String? subLabel;
  final bool included;
  final String? tag; // 'Safest'
  const PlanFeature(this.label, {this.included = true, this.subLabel, this.tag});
  factory PlanFeature.fromMap(Map<String, dynamic> m) => PlanFeature(
        m['label'] ?? '',
        included: m['included'] ?? true,
        subLabel: m['subLabel'],
        tag: m['tag'],
      );
}
