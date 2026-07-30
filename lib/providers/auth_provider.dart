import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import '../models/user_profile.dart';

class AuthProvider extends ChangeNotifier {
  static const _usersCollection = 'users';

  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  StreamSubscription<fb.User?>? _authSub;

  fb.User? _user;
  UserProfile? _profile;
  bool _loadingProfile = false;
  String? _lastError;

  /// False if Firebase.initializeApp() never succeeded (no network, bad
  /// config, ...). Sign-in is a hard requirement for this app, so there's
  /// no offline fallback here — but we must not crash, just surface it.
  bool get firebaseReady => Firebase.apps.isNotEmpty;

  fb.User? get user => _user;
  UserProfile? get profile => _profile;
  bool get isSignedIn => _user != null;
  bool get hasCompleteProfile => _profile?.isComplete ?? false;
  bool get loadingProfile => _loadingProfile;
  String? get lastError => _lastError;

  void initialize() {
    if (!firebaseReady) {
      _lastError = 'firebase-unavailable';
      return;
    }
    try {
      _authSub = fb.FirebaseAuth.instance.authStateChanges().listen(_onAuthChanged);
    } catch (error) {
      debugPrint('Failed to listen for auth state: $error');
      _lastError = 'firebase-unavailable';
      notifyListeners();
    }
  }

  Future<void> _onAuthChanged(fb.User? user) async {
    _user = user;
    _profile = null;
    notifyListeners();
    if (user != null) {
      await _loadProfile(user);
    }
    _syncPushIdentity(user);
  }

  /// Tags this device's push subscription with the signed-in user's uid (or
  /// clears it on sign-out) so notifications can be targeted per-user later.
  /// Best-effort: push works fine even if this fails.
  void _syncPushIdentity(fb.User? user) {
    if (kIsWeb) return;
    try {
      if (user != null) {
        OneSignal.login(user.uid);
      } else {
        OneSignal.logout();
      }
    } catch (error) {
      debugPrint('Failed to sync push identity: $error');
    }
  }

  Future<void> _loadProfile(fb.User user) async {
    _loadingProfile = true;
    notifyListeners();
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection(_usersCollection).doc(user.uid).get();
      _profile = snapshot.exists
          ? UserProfile.fromJson(snapshot.data()!)
          : UserProfile(
              uid: user.uid,
              email: user.email ?? '',
              fullName: user.displayName ?? '',
              phone: '',
              photoUrl: user.photoURL,
            );
    } catch (error) {
      debugPrint('Failed to load user profile: $error');
      _profile = UserProfile(
        uid: user.uid,
        email: user.email ?? '',
        fullName: user.displayName ?? '',
        phone: '',
        photoUrl: user.photoURL,
      );
    } finally {
      _loadingProfile = false;
      notifyListeners();
    }
  }

  Future<void> signInWithGoogle() async {
    _lastError = null;
    if (!firebaseReady) {
      _lastError = 'firebase-unavailable';
      notifyListeners();
      return;
    }
    try {
      if (kIsWeb) {
        await fb.FirebaseAuth.instance.signInWithPopup(fb.GoogleAuthProvider());
      } else {
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) return; // user cancelled the picker
        final googleAuth = await googleUser.authentication;
        final credential = fb.GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        await fb.FirebaseAuth.instance.signInWithCredential(credential);
      }
    } catch (error) {
      _lastError = error.toString();
      notifyListeners();
    }
  }

  Future<void> saveProfile({required String fullName, required String phone}) async {
    final user = _user;
    if (user == null) return;
    final existing = _profile;
    final profile = UserProfile(
      uid: user.uid,
      email: user.email ?? '',
      fullName: fullName.trim(),
      phone: phone.trim(),
      address: existing?.address ?? '',
      city: existing?.city ?? '',
      photoUrl: user.photoURL,
    );
    await FirebaseFirestore.instance
        .collection(_usersCollection)
        .doc(user.uid)
        .set(profile.toJson());
    _profile = profile;
    notifyListeners();
  }

  /// Called after a successful order so the next order can be prefilled
  /// automatically — best-effort, never blocks checkout.
  Future<void> saveAddress({required String address, required String city}) async {
    final user = _user;
    final existing = _profile;
    if (user == null || existing == null) return;
    final updated = existing.copyWith(address: address.trim(), city: city.trim());
    try {
      await FirebaseFirestore.instance
          .collection(_usersCollection)
          .doc(user.uid)
          .set(updated.toJson(), SetOptions(merge: true));
      _profile = updated;
      notifyListeners();
    } catch (error) {
      debugPrint('Failed to save address for next order: $error');
    }
  }

  Future<void> signOut() async {
    if (!firebaseReady) return;
    await fb.FirebaseAuth.instance.signOut();
    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
