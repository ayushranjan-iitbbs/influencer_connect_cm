import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';
import '../../core/constants/app_enums.dart';

/// Handles the MSG91 -> Firestore bridge.
///
/// IMPORTANT (auth-bug pattern you use): we do NOT auto-create a Firestore doc
/// on a missing user during *login*. checkUserExists returns {docExists:false}
/// so the UI can route an unregistered number to registration instead of
/// leaving a phantom logged-in state.
class AuthService {
  AuthService(this._db, this._auth);
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  /// Deterministic uid from mobile so the same number maps to the same doc.
  String uidFor(String mobile12) => 'u_$mobile12';

  /// Pre-check used before sending OTP on the LOGIN path.
  /// Returns true only if a registered user doc already exists.
  Future<bool> userExists(String mobile12) async {
    final snap = await _users.doc(uidFor(mobile12)).get();
    return snap.exists;
  }

  Future<AppUser?> fetchUser(String mobile12) async {
    final snap = await _users.doc(uidFor(mobile12)).get();
    if (!snap.exists) return null;
    return AppUser.fromMap(snap.id, snap.data()!);
  }

  /// Creates a fresh user doc on REGISTER (never on login).
  Future<AppUser> registerUser({
    required String mobile12,
    required UserRole role,
    String? referredBy,
  }) async {
    final uid = uidFor(mobile12);
    final user = AppUser(
      uid: uid,
      mobile: mobile12,
      role: role,
      referralCode: _generateReferralCode(),
    );
    await _users.doc(uid).set({
      ...user.toMap(),
      if (referredBy != null && referredBy.isNotEmpty) 'referredBy': referredBy,
    });
    return user;
  }

  Stream<AppUser?> watchUser(String uid) => _users
      .doc(uid)
      .snapshots()
      .map((s) => s.exists ? AppUser.fromMap(s.id, s.data()!) : null);

  Future<void> updateUser(String uid, Map<String, dynamic> patch) =>
      _users.doc(uid).update(patch);

  /// Optional: sign into Firebase Auth with a custom token minted by your
  /// Cloud Function after MSG91 verify (gives you real security-rule identity).
  Future<void> signInWithCustomToken(String token) =>
      _auth.signInWithCustomToken(token).then((_) {});

  /// Prototype fallback so Firestore/Storage rules that require auth can work
  /// even when the MSG91 flow does not mint a Firebase custom token yet.
  Future<bool> ensureSignedIn() async {
    if (_auth.currentUser != null) return true;
    try {
      await _auth.signInAnonymously();
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'admin-restricted-operation') {
        return false;
      }
      rethrow;
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _generateReferralCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    final r = Random.secure();
    final letters =
        List.generate(3, (_) => chars[r.nextInt(chars.length)]).join();
    final digits = (100 + r.nextInt(900)).toString();
    return '$letters$digits';
  }
}
