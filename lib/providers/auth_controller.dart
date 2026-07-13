import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/config/app_config.dart';
import '../core/constants/app_enums.dart';
import '../core/utils/validators.dart';
import 'providers.dart';

class AuthFlowState {
  final bool loading;
  final String? error;
  final bool otpSent;
  final bool isNewUser;
  final UserRole role;
  final String mobile12;
  final String? referredBy;
  const AuthFlowState({
    this.loading = false,
    this.error,
    this.otpSent = false,
    this.isNewUser = false,
    this.role = UserRole.creator,
    this.mobile12 = '',
    this.referredBy,
  });
  AuthFlowState copyWith({
    bool? loading,
    String? error,
    bool? otpSent,
    bool? isNewUser,
    UserRole? role,
    String? mobile12,
    String? referredBy,
  }) =>
      AuthFlowState(
        loading: loading ?? this.loading,
        error: error,
        otpSent: otpSent ?? this.otpSent,
        isNewUser: isNewUser ?? this.isNewUser,
        role: role ?? this.role,
        mobile12: mobile12 ?? this.mobile12,
        referredBy: referredBy ?? this.referredBy,
      );
}

class AuthController extends StateNotifier<AuthFlowState> {
  AuthController(this._ref) : super(const AuthFlowState());
  final Ref _ref;

  void setRole(UserRole r) => state = state.copyWith(role: r);

  /// Sends OTP. Role-lock (one number = one role) is a BEST-EFFORT pre-check:
  /// it only blocks when we positively know the stored role differs. Any
  /// Firestore read/parse hiccup NEVER blocks the OTP from being sent.
  Future<void> sendOtp(String rawMobile) async {
    if (!Validators.isValidIndianMobile(rawMobile)) {
      state = state.copyWith(error: 'Enter a valid 10-digit mobile number');
      return;
    }
    final mobile12 = Validators.normalizeMobile(rawMobile);
    final isAdmin = AppConfig.adminPhones.contains(mobile12);
    state = state.copyWith(loading: true, error: null, mobile12: mobile12);

    try {
      bool exists = false;
      UserRole? existingRole;

      // Best-effort lookup. If it throws (rules/parse/network), we DON'T block.
      try {
        final existing =
            await _ref.read(authServiceProvider).fetchUser(mobile12);
        exists = existing != null;
        existingRole = existing?.role;
      } catch (_) {
        try {
          exists = await _ref.read(authServiceProvider).userExists(mobile12);
        } catch (_) {
          exists = false; // treat as new; verify step will register safely
        }
      }

      // Role lock: only when we DEFINITELY know a different role, and not admin.
      if (!isAdmin && existingRole != null && existingRole != state.role) {
        state = state.copyWith(
          loading: false,
          error: 'This number is registered as ${existingRole.label}. '
              'Please continue as ${existingRole.label}.',
        );
        return;
      }

      final ok = await _ref.read(msg91Provider).sendOtp(mobile12);
      if (!ok) throw Exception('Could not send OTP. Please try again.');

      state = state.copyWith(loading: false, otpSent: true, isNewUser: !exists);
    } catch (e) {
      state = state.copyWith(loading: false, error: _clean(e));
    }
  }

  Future<bool> verifyOtp(String otp) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final ok = await _ref.read(msg91Provider).verifyOtp(state.mobile12, otp);
      if (!ok) {
        state = state.copyWith(loading: false, error: 'Invalid OTP');
        return false;
      }
      final auth = _ref.read(authServiceProvider);

      // Establish a Firebase auth session (anonymous) so Storage/Firestore
      // requests carry request.auth. Requires Anonymous sign-in to be ENABLED
      // in Firebase Console → Authentication → Sign-in method.
      // We surface (not swallow) this error, because image upload etc. depend on it.
      await auth.ensureSignedIn();

      // If the user doc doesn't exist yet, register it now (best-effort re-check).
      var needsRegister = state.isNewUser;
      try {
        needsRegister = !(await auth.userExists(state.mobile12));
      } catch (_) {/* keep flag as-is */}

      if (needsRegister) {
        await auth.registerUser(
            mobile12: state.mobile12,
            role: state.role,
            referredBy: state.referredBy);
      }

      final uid = auth.uidFor(state.mobile12);
      final isAdmin = AppConfig.adminPhones.contains(state.mobile12);
      await _ref.read(sharedPrefsProvider)?.setString('uid', uid);
      if (isAdmin) {
        await _ref
            .read(sharedPrefsProvider)
            ?.setString(adminRoleOverridePrefsKey, state.role.id);
        _ref.read(adminRoleOverrideProvider.notifier).state = state.role;
      } else {
        await _ref.read(sharedPrefsProvider)?.remove(adminRoleOverridePrefsKey);
        _ref.read(adminRoleOverrideProvider.notifier).state = null;
      }
      _ref.read(sessionUidProvider.notifier).state = uid;
      state = state.copyWith(loading: false);
      return true;
    } catch (e) {
      state = state.copyWith(loading: false, error: _friendly(e));
      return false;
    }
  }

  Future<void> resend() async {
    try {
      await _ref.read(msg91Provider).resendOtp(state.mobile12);
    } catch (e) {
      state = state.copyWith(error: _clean(e));
    }
  }

  Future<void> logout() async {
    await _ref.read(sharedPrefsProvider)?.remove('uid');
    await _ref.read(sharedPrefsProvider)?.remove(adminRoleOverridePrefsKey);
    try {
      await _ref.read(authServiceProvider).signOut();
    } catch (_) {}
    _ref.read(adminRoleOverrideProvider.notifier).state = null;
    _ref.read(sessionUidProvider.notifier).state = null;
    state = const AuthFlowState();
  }

  void reset() => state = const AuthFlowState();

  String _clean(Object e) => e.toString().replaceFirst('Exception: ', '');

  /// Turns the raw Firebase error into something readable, and gives a clear
  /// hint for the most common setup miss (Anonymous auth disabled).
  String _friendly(Object e) {
    final s = e.toString();
    if (s.contains('admin-restricted-operation') ||
        s.contains('operation-not-allowed')) {
      return 'Enable Anonymous sign-in in Firebase Console → Authentication → '
          'Sign-in method, then try again.';
    }
    return _clean(e);
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthFlowState>(
        (ref) => AuthController(ref));