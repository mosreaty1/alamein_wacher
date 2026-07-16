import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/pickup_details.dart';

class OrdersProvider extends ChangeNotifier {
  static const _prefsKey = 'laundry_orders';
  static const _uuid = Uuid();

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
    );
    _orders.add(order);
    notifyListeners();
    await _persist();
    return order;
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _prefsKey,
      _orders.map((o) => jsonEncode(o.toJson())).toList(),
    );
  }
}
