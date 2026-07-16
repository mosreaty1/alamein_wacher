import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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
  }

  Future<LaundryOrder> placeOrder({
    required List<CartItem> cartLines,
    required PickupDetails pickupDetails,
    required double subtotal,
    required double deliveryFee,
    required double total,
    required String userId,
    required String userEmail,
  }) async {
    final order = LaundryOrder(
      id: _uuid.v4().substring(0, 8).toUpperCase(),
      items: cartLines
          .map((c) => OrderLineItem(
                type: c.item.type,
                quantity: c.quantity,
                ironRequested: c.ironRequested,
                washPrice: c.item.washPrice,
                ironPrice: c.item.ironPrice,
              ))
          .toList(),
      pickupDetails: pickupDetails,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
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
}
