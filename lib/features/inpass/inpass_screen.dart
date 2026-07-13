import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/inpass_plan.dart';
import '../../providers/providers.dart';

class InPassScreen extends ConsumerStatefulWidget {
  const InPassScreen({super.key});
  @override
  ConsumerState<InPassScreen> createState() => _InPassScreenState();
}

class _InPassScreenState extends ConsumerState<InPassScreen>
    with SingleTickerProviderStateMixin {
  late Razorpay _razorpay;
  InPassTier _selected = InPassTier.pro;
  InPassPlan? _payingPlan;

  late AnimationController _priceController;
  // single value, we derive all phases from _priceController.value directly

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onError);

    _priceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    // Auto-play on start since Pro is default
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _priceController.forward();
    });
  }

  @override
  void dispose() {
    _razorpay.clear();
    _priceController.dispose();
    super.dispose();
  }

  void _triggerPriceAnimation() {
    _priceController.reset();
    Future.delayed(const Duration(milliseconds: 220), () {
      if (mounted) _priceController.forward();
    });
  }

  /// Animated price reveal: ₹1999 struck → ₹999 struck → ₹499 pops in same spot.
  Widget _animatedProPrice() {
    return AnimatedBuilder(
      animation: _priceController,
      builder: (context, _) {
        final p = _priceController.value;

        // --- Phase 1: 0.00–0.32 show ₹1999 with strike drawing ---
        if (p < 0.32) {
          final strikeP = ((p - 0.04) / 0.28).clamp(0.0, 1.0);
          return _strikePriceWidget('₹1999', strikeP, 130.0);
        }

        // --- Phase 2: 0.32–0.65 show ₹999 with strike drawing ---
        if (p < 0.65) {
          final fadeIn = ((p - 0.32) / 0.06).clamp(0.0, 1.0);
          final strikeP = ((p - 0.38) / 0.27).clamp(0.0, 1.0);
          return Opacity(
            opacity: fadeIn,
            child: _strikePriceWidget('₹999', strikeP, 100.0),
          );
        }

        // --- Phase 3: 0.65–1.0 ₹499 pops in with elastic scale ---
        final rawScale = ((p - 0.65) / 0.35).clamp(0.0, 1.0);
        final scale = Curves.elasticOut.transform(rawScale);
        return Transform.scale(
          scale: scale.clamp(0.0, 1.5),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.gold, width: 1.5),
            ),
            child: const Text(
              '₹499',
              style: TextStyle(
                color: AppColors.gold,
                fontSize: 40,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _strikePriceWidget(
      String label, double strikeProgress, double strikeWidth) {
    return Stack(children: [
      Text(label,
          style: const TextStyle(
              color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
      Positioned.fill(
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(
            height: 4,
            width: strikeWidth * strikeProgress,
            decoration: BoxDecoration(
              color: AppColors.danger,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    ]);
  }

  void _onSuccess(PaymentSuccessResponse r) async {
    final uid = ref.read(sessionUidProvider);
    if (uid != null && _payingPlan != null) {
      await ref.read(authServiceProvider).updateUser(uid, {
        'inPassTier': _payingPlan!.tier.name,
        'inPassPaymentId': r.paymentId,
        'inPassPurchasedAt': DateTime.now(),
      });
      // Record for the Admin revenue panel.
      await ref.read(firestoreServiceProvider).recordPurchase(
          uid: uid,
          plan: _payingPlan!.title,
          amount: _payingPlan!.price,
          paymentId: r.paymentId);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('inPass activated 🎉'),
          backgroundColor: AppColors.success));
      Navigator.pop(context);
    }
  }

  void _onError(PaymentFailureResponse r) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Payment failed: ${r.message ?? ""}'),
          backgroundColor: AppColors.danger));
    }
  }

  void _pay(InPassPlan plan) {
    final activeTier = ref.read(currentUserProvider).valueOrNull?.inPassTier ??
        InPassTier.none;
    if (activeTier == plan.tier && activeTier != InPassTier.none) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This is your current plan')),
        );
      }
      return;
    }
    if (plan.price == 0) {
      // Lite is free — just set the tier.
      final uid = ref.read(sessionUidProvider);
      if (uid != null) {
        ref.read(authServiceProvider).updateUser(uid, {'inPassTier': 'lite'});
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('inPass Lite activated')));
        Navigator.pop(context);
      }
      return;
    }
    _payingPlan = plan;
    final user = ref.read(currentUserProvider).valueOrNull;
    // Always charge the discounted final price (₹499 for Pro)
    final chargeAmount = (plan.tier == InPassTier.pro) ? 499 : plan.price;
    _razorpay.open({
      'key': AppConfig.razorpayKeyId,
      'amount': chargeAmount * 100, // paise
      'name': AppConfig.appName,
      'description': 'inPass ${plan.title}',
      'prefill': {'contact': user?.mobile ?? '', 'email': user?.email ?? ''},
      'theme': {'color': '#6C4FE0'},
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final plans = ref.watch(inPassPlansProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: plans.when(
          loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.gold)),
          error: (e, _) => Center(
              child: Text('$e', style: const TextStyle(color: Colors.white54))),
          data: (list) {
            if (list.isEmpty) {
              return const Center(
                  child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                          'No inPass plans yet.\nAdmin → Admin Panel → inPass → add default plans.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white54))));
            }
            final plan = list.firstWhere((p) => p.tier == _selected,
                orElse: () => list.first);
            final currentTier = user?.inPassTier ?? InPassTier.none;
            final isCurrentPlan =
                currentTier == plan.tier && currentTier != InPassTier.none;
            final isIncludedByPro =
                currentTier == InPassTier.pro && plan.tier == InPassTier.lite;

            final ctaLabel = isCurrentPlan
                ? 'Current Plan'
                : isIncludedByPro
                    ? 'Included in Pro'
                    : plan.tier == InPassTier.pro
                        ? (currentTier == InPassTier.lite
                            ? 'Upgrade to Pro'
                            : 'Unlock Now 🔓')
                        : 'Get Lite Access';

            final ctaEnabled = !isCurrentPlan && !isIncludedByPro;
            return ListView(padding: const EdgeInsets.all(20), children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(
                      'EXCLUSIVE OFFER FOR ${(user?.name ?? "YOU").toUpperCase().split(" ").first}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, color: Colors.black)),
                ),
                const Spacer(),
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white)),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                Text('inPass',
                    style:
                        AppText.h1.copyWith(color: Colors.white, fontSize: 40)),
                const Spacer(),
                _toggle(list),
              ]),
              const SizedBox(height: 20),
              _planCard(plan),
              const SizedBox(height: 24),
              const Center(
                  child: Text('TRUSTED BY 53827+ BRANDS',
                      style: TextStyle(
                          color: Colors.white38,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700))),
              const SizedBox(height: 30),
              GestureDetector(
                onTap: ctaEnabled ? () => _pay(plan) : null,
                child: Container(
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      gradient: ctaEnabled
                          ? AppColors.goldGradient
                          : const LinearGradient(
                              colors: [Color(0xFF4A4A4A), Color(0xFF3A3A3A)]),
                      borderRadius: BorderRadius.circular(30)),
                  child: Text(ctaLabel,
                      style: TextStyle(
                          color: ctaEnabled ? Colors.black : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                  child: Text(
                      'By placing this order, you agree to the Terms of Service and Privacy Policy.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white38, fontSize: 12))),
            ]);
          },
        ),
      ),
    );
  }

  Widget _toggle(List<InPassPlan> list) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: Colors.white12, borderRadius: BorderRadius.circular(30)),
        child: Row(children: [
          for (final t in [InPassTier.lite, InPassTier.pro])
            GestureDetector(
              onTap: () {
                setState(() => _selected = t);
                if (t == InPassTier.pro) _triggerPriceAnimation();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                decoration: BoxDecoration(
                  gradient: _selected == t ? AppColors.goldGradient : null,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(children: [
                  Text(t == InPassTier.lite ? 'Lite' : 'Pro',
                      style: TextStyle(
                          color: _selected == t ? Colors.black : Colors.white,
                          fontWeight: FontWeight.w700)),
                  if (t == InPassTier.pro)
                    const Icon(Icons.auto_awesome, size: 14),
                ]),
              ),
            ),
        ]),
      );

  Widget _planCard(InPassPlan plan) {
    final isPro = plan.tier == InPassTier.pro;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: isPro
                ? [const Color(0xFF6B5615), const Color(0xFF1A1407)]
                : [const Color(0xFF2A2A2A), const Color(0xFF101010)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withOpacity(0.5)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          if (isPro)
            _animatedProPrice()
          else
            Text(Money.inr(plan.price),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w900)),
          Text(' /${plan.period}',
              style: const TextStyle(color: Colors.white70)),
          const Spacer(),
          if (plan.badge != null)
            Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: AppColors.goldDark,
                    borderRadius: BorderRadius.circular(8)),
                child: Text(plan.badge!,
                    style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                        fontSize: 12))),
        ]),
        const SizedBox(height: 14),
        Wrap(
            spacing: 8,
            children: plan.highlights
                .map((h) => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20)),
                    child: Text(h,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 12))))
                .toList()),
        const SizedBox(height: 18),
        ...plan.features.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(children: [
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(f.label,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16)),
                      if (f.subLabel != null)
                        Text(f.subLabel!,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 12)),
                    ])),
                if (f.tag != null)
                  Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(20)),
                      child: Text(f.tag!,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 11))),
                Icon(f.included ? Icons.check : Icons.close,
                    color: f.included ? AppColors.success : AppColors.danger),
              ]),
            )),
      ]),
    );
  }
}
