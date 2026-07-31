import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';

/// App-wide operational settings (delivery fee, pickup time slots) managed
/// entirely from the admin dashboard's Settings tab — no hardcoded fallback,
/// same philosophy as CatalogProvider.
class SettingsProvider extends ChangeNotifier {
  static const _prefsKey = 'app_settings_cache';
  static const _docPath = 'settings/app';

  AppSettings? _settings;
  bool _loading = true;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;
  StreamSubscription<fb.User?>? _authSub;

  AppSettings? get settings => _settings;
  bool get loading => _loading;
  double get deliveryFee => _settings?.deliveryFee ?? 0;
  double get expressFee => _settings?.expressFee ?? 0;
  List<String> get timeSlots => _settings?.timeSlots ?? const [];
  bool get popupEnabled => _settings?.popupEnabled ?? false;
  String get popupText => _settings?.popupText ?? '';
  String get popupButtonText => _settings?.popupButtonText ?? '';
  String get popupButtonLink => _settings?.popupButtonLink ?? '';
  String get supportWhatsapp => _settings?.supportWhatsapp ?? '';
  String get supportCallNumber => _settings?.supportCallNumber ?? '';
  String get supportFacebookUrl => _settings?.supportFacebookUrl ?? '';

  Future<void> initialize() async {
    await _loadCache();
    if (Firebase.apps.isEmpty) return;
    // Re-subscribes on every auth change rather than once at startup: on a
    // fresh install the very first subscribe attempt can land before
    // Firebase Auth finishes restoring/completing sign-in, and Firestore
    // never auto-retries a listener that failed with permission-denied —
    // it would otherwise stay empty until the app is fully restarted.
    _authSub = fb.FirebaseAuth.instance.authStateChanges().listen((user) {
      _sub?.cancel();
      _sub = null;
      if (user == null) return;
      try {
        _sub = FirebaseFirestore.instance
            .doc(_docPath)
            .snapshots()
            .listen(_onSnapshot, onError: (error) {
          debugPrint('Settings listener error: $error');
        });
      } catch (error) {
        debugPrint('Failed to subscribe to settings: $error');
      }
    });
  }

  void _onSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    _settings = snapshot.exists && snapshot.data() != null
        ? AppSettings.fromJson(snapshot.data()!)
        : null;
    _loading = false;
    notifyListeners();
    _saveCache();
  }

  Future<void> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null) {
        _settings = AppSettings.fromJson(
            jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (error) {
      debugPrint('Failed to load cached settings: $error');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settings = _settings;
      if (settings == null) {
        await prefs.remove(_prefsKey);
      } else {
        await prefs.setString(_prefsKey, jsonEncode(settings.toJson()));
      }
    } catch (error) {
      debugPrint('Failed to cache settings: $error');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}
