import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/auth_controller.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/animations.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final UserRole role;
  const LoginScreen({super.key, required this.role});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(authControllerProvider.notifier).setRole(widget.role));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    // Close the keyboard first so the tap always registers in one go,
    // then trigger OTP send. (Fixes the "tap two-three times" issue.)
    FocusScope.of(context).unfocus();
    ref.read(authControllerProvider.notifier).sendOtp(_ctrl.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final notifier = ref.read(authControllerProvider.notifier);

    ref.listen(authControllerProvider, (prev, next) {
      if (next.otpSent && (prev?.otpSent != true) && !_navigated) {
        _navigated = true;
        context.push('/otp').then((_) => _navigated = false);
      }
      if (next.error != null && next.error != prev?.error) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(next.error!),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ));
      }
    });

    final r = widget.role;
    final perks = switch (r) {
      UserRole.creator => ['Get top brand Collabs', '0% Commission'],
      UserRole.business => ['Hire Verified Creators', '0% Commission'],
      UserRole.agency => ['Hire Verified Creators', '0% Commission'],
    };
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        // Fills the ENTIRE screen incl. behind system bars => no white strips.
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              // Back button
              Positioned(
                top: 4,
                left: 4,
                child: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24, 70, 24, 24 + bottomInset),
                child: Column(children: [
                  const SizedBox(height: 20),
                  FadeSlideIn(
                      delay: const Duration(milliseconds: 60),
                      child: const AppLogo(size: 92)),
                  const SizedBox(height: 26),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 140),
                    child: Text('Login or Sign Up\nas ${r.label}!',
                        textAlign: TextAlign.center,
                        style: AppText.h1.copyWith(
                            color: Colors.white, fontSize: 26, height: 1.2)),
                  ),
                  const SizedBox(height: 14),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 220),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 14,
                      children: [
                        for (final p in perks)
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.check_circle,
                                color: Color(0xFF49E0A0), size: 18),
                            const SizedBox(width: 5),
                            Text(p,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600)),
                          ]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 34),
                  // SOLID white field + dark text => always readable.
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 300),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.12),
                              blurRadius: 12,
                              offset: const Offset(0, 4))
                        ],
                      ),
                      child: Row(children: [
                        const SizedBox(width: 16),
                        const Icon(Icons.phone, color: AppColors.primary),
                        const SizedBox(width: 8),
                        const Text('+91',
                            style: TextStyle(
                                color: AppColors.textDark,
                                fontSize: 17,
                                fontWeight: FontWeight.w700)),
                        Container(
                            width: 1,
                            height: 26,
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            color: AppColors.border),
                        Expanded(
                          child: TextField(
                            controller: _ctrl,
                            focusNode: _focus,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submit(),
                            cursorColor: AppColors.primary,
                            style: AppText.h3.copyWith(
                                fontSize: 18,
                                color: AppColors.textDark,
                                letterSpacing: 0.5),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            decoration: InputDecoration(
                              hintText: 'Mobile number',
                              hintStyle: AppText.muted.copyWith(fontSize: 16),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              errorBorder: InputBorder.none,
                              focusedErrorBorder: InputBorder.none,
                              filled: false,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 360),
                    child: PrimaryButton(
                      label: 'Get OTP',
                      loading: state.loading,
                      gradient: const LinearGradient(
                          colors: [Colors.white, Color(0xFFF3F0FF)]),
                      textColor: AppColors.primary,
                      icon: Icons.sms_outlined,
                      onTap: _submit,
                    ),
                  ),
                  const SizedBox(height: 50),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 440),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(color: Colors.white38),
                      ),
                      child: const Text(
                        '🎁  Welcome Offer: Get 100% Cashback on your first 3 campaigns!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            height: 1.3),
                      ),
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
