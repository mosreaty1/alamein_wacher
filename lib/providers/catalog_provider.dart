import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/catalog_item.dart';

class CatalogProvider extends ChangeNotifier {
  static const _prefsKey = 'catalog_cache';
  static const _collection = 'catalog_items';

  List<CatalogItem> _items = defaultCatalogSeed;
  bool _loading = true;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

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
  }

  void _onSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    if (snapshot.docs.isEmpty) return;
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
    super.dispose();
  }
}
