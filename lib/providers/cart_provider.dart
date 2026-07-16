import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/cloth_item.dart';

class CartProvider extends ChangeNotifier {
  static const double deliveryFee = 20;

  final Map<ClothItemType, CartItem> _items = {
    for (final c in catalog) c.type: CartItem(item: c),
  };

  Map<ClothItemType, CartItem> get items => _items;

  List<CartItem> get selectedLines =>
      _items.values.where((c) => c.quantity > 0).toList();

  int get totalPieces =>
      _items.values.fold(0, (sum, c) => sum + c.quantity);

  double get subtotal =>
      _items.values.fold(0.0, (sum, c) => sum + c.lineTotal);

  double get total => selectedLines.isEmpty ? 0 : subtotal + deliveryFee;

  void setQuantity(ClothItemType type, int quantity) {
    final current = _items[type]!;
    final q = quantity.clamp(0, 99);
    _items[type] = current.copyWith(
      quantity: q,
      ironRequested: q == 0 ? false : current.ironRequested,
    );
    notifyListeners();
  }

  void increment(ClothItemType type) {
    final current = _items[type]!;
    setQuantity(type, current.quantity + 1);
  }

  void decrement(ClothItemType type) {
    final current = _items[type]!;
    if (current.quantity == 0) return;
    setQuantity(type, current.quantity - 1);
  }

  void toggleIron(ClothItemType type, bool value) {
    final current = _items[type]!;
    _items[type] = current.copyWith(ironRequested: value);
    notifyListeners();
  }

  void clear() {
    for (final type in _items.keys.toList()) {
      _items[type] = CartItem(item: _items[type]!.item);
    }
    notifyListeners();
  }
}
