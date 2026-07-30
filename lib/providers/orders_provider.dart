import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/pickup_details.dart';

class OrdersProvider extends ChangeNotifier {
  static const _prefsKey = 'laundry_orders';
  static const _uuid = Uuid();
  static const _ordersCollection = 'orders';

  final List<LaundryOrder> _orders = [];

  StreamSubscription<fb.User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ordersSub;

  List<LaundryOrder> get orders =>
      List.unmodifiable(_orders.reversed);

  Future<void> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_prefsKey) ?? [];
    _orders
      ..clear()
      ..addAll(raw.map((s) => LaundryOrder.fromJson(
          jsonDecode(s) as Map<String, dynamic>)));
    notifyListeners();
    _listenForStatusUpdates();
  }

  /// Keeps each order's status in sync with the admin dashboard: whenever an
  /// admin changes an order's status in Firestore, that change is reflected
  /// here live, without the customer needing to reopen or refresh the app.
  void _listenForStatusUpdates() {
    if (Firebase.apps.isEmpty) return;
    _authSub = fb.FirebaseAuth.instance.authStateChanges().listen((user) {
      _ordersSub?.cancel();
      _ordersSub = null;
      if (user == null) return;
      _ordersSub = FirebaseFirestore.instance
          .collection(_ordersCollection)
          .where('userId', isEqualTo: user.uid)
          .snapshots()
          .listen(
        _applyRemoteStatusChanges,
        onError: (Object error) {
          debugPrint('Order status listener failed: $error');
        },
      );
    });
  }

  Future<void> _applyRemoteStatusChanges(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) async {
    var changed = false;
    for (final change in snapshot.docChanges) {
      final data = change.doc.data();
      final statusName = data?['status'] as String?;
      if (statusName == null) continue;
      OrderStatus status;
      try {
        status = OrderStatus.values.byName(statusName);
      } catch (_) {
        continue;
      }
      final index = _orders.indexWhere((o) => o.id == change.doc.id);
      if (index != -1 && _orders[index].status != status) {
        _orders[index] = _orders[index].copyWithStatus(status);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
      await _persist();
    }
  }

  Future<LaundryOrder> placeOrder({
    required List<CartItem> cartLines,
    required PickupDetails pickupDetails,
    required double subtotal,
    required double deliveryFee,
    required bool isExpress,
    required double expressFee,
    required double total,
    required String userId,
    required String userEmail,
  }) async {
    final orderId = _uuid.v4().substring(0, 8).toUpperCase();

    final items = <OrderLineItem>[];
    for (final line in cartLines) {
      final photoUrls = <String?>[];
      for (var i = 0; i < line.photos.length; i++) {
        photoUrls.add(
          await _uploadPhoto(line.photos[i], userId, orderId, line.item.id, i),
        );
      }
      items.add(OrderLineItem(
        itemId: line.item.id,
        nameEn: line.item.nameEn,
        nameAr: line.item.nameAr,
        quantity: line.quantity,
        ironRequested: line.ironRequested,
        washPrice: line.item.washPrice,
        ironPrice: line.item.ironPrice,
        photoUrls: photoUrls,
      ));
    }

    final order = LaundryOrder(
      id: orderId,
      items: items,
      pickupDetails: pickupDetails,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      isExpress: isExpress,
      expressFee: expressFee,
      total: total,
      createdAt: DateTime.now(),
      userId: userId,
      userEmail: userEmail,
    );
    _orders.add(order);
    notifyListeners();
    await _persist();
    unawaited(_syncToFirestore(order));
    return order;
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _prefsKey,
      _orders.map((o) => jsonEncode(o.toJson())).toList(),
    );
  }

  /// Best-effort upload: if it fails (no network, etc.) the order still
  /// goes through without a photo rather than blocking checkout.
  Future<String?> _uploadPhoto(
    XFile? photo,
    String userId,
    String orderId,
    String itemId,
    int index,
  ) async {
    if (photo == null) return null;
    try {
      final bytes = await photo.readAsBytes();
      final ref = FirebaseStorage.instance
          .ref('order_photos/$userId/$orderId/${itemId}_$index.jpg');
      await ref.putData(
        bytes,
        SettableMetadata(contentType: photo.mimeType ?? 'image/jpeg'),
      );
      return await ref.getDownloadURL();
    } catch (error) {
      debugPrint('Failed to upload photo for $itemId: $error');
      return null;
    }
  }

  /// Best-effort push to Firestore so the admin dashboard can see the order.
  /// Failures (e.g. no network) are swallowed: the order still exists
  /// locally, which is the source of truth for the customer app.
  Future<void> _syncToFirestore(LaundryOrder order) async {
    try {
      await FirebaseFirestore.instance
          .collection(_ordersCollection)
          .doc(order.id)
          .set({
        ...order.toJson(),
        'createdAtTimestamp': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      debugPrint('Failed to sync order ${order.id} to Firestore: $error');
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _ordersSub?.cancel();
    super.dispose();
  }
}
