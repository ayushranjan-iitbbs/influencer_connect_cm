import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/auth_controller.dart';
import '../../providers/providers.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/animations.dart';

/// Set this to match the OTP length configured in your MSG91 template.
/// MSG91 sends a 4-digit OTP by default unless you've set up a 6-digit template.
const int kOtpLength = 4;

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});
  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otp = TextEditingController();

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final notifier = ref.read(authControllerProvider.notifier);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final defaultPin = PinTheme(
      width: 50,
      height: 58,
      textStyle: AppText.h2.copyWith(color: Colors.white),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white30),
      ),
    );

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + bottomInset),
            child: Column(children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back, color: Colors.white)),
              ),
              const SizedBox(height: 24),
              FadeSlideIn(
                  delay: const Duration(milliseconds: 60),
                  child: const AppLogo(size: 88)),
              const SizedBox(height: 26),
              FadeSlideIn(
                  delay: const Duration(milliseconds: 140),
                  child: Text('Verify your number',
                      style: AppText.h1
                          .copyWith(color: Colors.white, fontSize: 26))),
              const SizedBox(height: 8),
              FadeSlideIn(
                  delay: const Duration(milliseconds: 200),
                  child: Text('OTP sent to +${state.mobile12}',
                      style: const TextStyle(
                          color: Colors.white70, fontWeight: FontWeight.w500))),
              const SizedBox(height: 34),
              FadeSlideIn(
                delay: const Duration(milliseconds: 280),
                child: Pinput(
                  length: kOtpLength,
                  controller: _otp,
                  defaultPinTheme: defaultPin,
                  focusedPinTheme: defaultPin.copyWith(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white, width: 1.6),
                    ),
                  ),
                  showCursor: true,
                  onCompleted: (_) => _verify(notifier),
                ),
              ),
              const SizedBox(height: 30),
              FadeSlideIn(
                delay: const Duration(milliseconds: 340),
                child: PrimaryButton(
                  label: 'Verify & Continue',
                  loading: state.loading,
                  gradient: const LinearGradient(
                      colors: [Colors.white, Color(0xFFF3F0FF)]),
                  textColor: AppColors.primary,
                  onTap: () => _verify(notifier),
                ),
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () {
                  notifier.resend();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('OTP resent'),
                      behavior: SnackBarBehavior.floating));
                },
                child: const Text('Resend OTP',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Future<void> _verify(AuthController notifier) async {
    FocusScope.of(context).unfocus();
    final ok = await notifier.verifyOtp(_otp.text.trim());
    if (!ok || !mounted) return;
    final user = await ref
        .read(authServiceProvider)
        .fetchUser(ref.read(authControllerProvider).mobile12);
    final selectedRole = ref.read(adminRoleOverrideProvider) ??
        user?.role ??
        ref.read(authControllerProvider).role;
    final isBrand =
        selectedRole == UserRole.business || selectedRole == UserRole.agency;
    if (!mounted) return;
    final isProfileComplete = user != null &&
        (isBrand
            ? user.businessName.trim().isNotEmpty
            : user.name.trim().isNotEmpty && user.category.trim().isNotEmpty);
    if (isProfileComplete) {
      context.go('/home');
    } else {
      context.go(isBrand ? '/verify-business' : '/profile-setup');
    }
  }
}