import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/catalog_item.dart';

class CatalogProvider extends ChangeNotifier {
  static const _prefsKey = 'catalog_cache';
  static const _collection = 'catalog_items';

  List<CatalogItem> _items = [];
  bool _loading = true;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  StreamSubscription<fb.User?>? _authSub;

  List<CatalogItem> get items => _items.where((i) => i.active).toList();
  bool get loading => _loading;

  CatalogItem? byId(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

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
            .collection(_collection)
            .orderBy('sortOrder')
            .snapshots()
            .listen(_onSnapshot, onError: (error) {
          debugPrint('Catalog listener error: $error');
        });
      } catch (error) {
        debugPrint('Failed to subscribe to catalog: $error');
      }
    });
  }

  void _onSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    _items = snapshot.docs
        .map((d) => CatalogItem.fromJson(d.id, d.data()))
        .toList();
    _loading = false;
    notifyListeners();
    _saveCache();
  }

  Future<void> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null) {
        final decoded = jsonDecode(raw) as List;
        _items = decoded
            .map((e) => CatalogItem.fromJson(
                e['id'] as String, e as Map<String, dynamic>))
            .toList();
      }
    } catch (error) {
      debugPrint('Failed to load cached catalog: $error');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = _items.map((i) => {'id': i.id, ...i.toJson()}).toList();
      await prefs.setString(_prefsKey, jsonEncode(encoded));
    } catch (error) {
      debugPrint('Failed to cache catalog: $error');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}
