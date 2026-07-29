import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/cart_item.dart';
import '../models/catalog_item.dart';

class CartProvider extends ChangeNotifier {
  double _deliveryFee = 0;

  Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => _items;
  double get deliveryFee => _deliveryFee;

  List<CartItem> get selectedLines =>
      _items.values.where((c) => c.quantity > 0).toList();

  int get totalPieces => _items.values.fold(0, (sum, c) => sum + c.quantity);

  double get subtotal =>
      _items.values.fold(0.0, (sum, c) => sum + c.lineTotal);

  double get total => selectedLines.isEmpty ? 0 : subtotal + _deliveryFee;

  /// Keeps the cart in sync with the live catalog: adds newly published
  /// items, drops ones that were removed, and refreshes price/name changes
  /// on existing lines without touching what the user already picked.
  void syncCatalog(List<CatalogItem> catalogItems) {
    final updated = <String, CartItem>{};
    for (final catalogItem in catalogItems) {
      final existing = _items[catalogItem.id];
      updated[catalogItem.id] = CartItem(
        item: catalogItem,
        quantity: existing?.quantity ?? 0,
        ironRequested: existing?.ironRequested ?? false,
        photo: existing?.photo,
      );
    }
    _items = updated;
    notifyListeners();
  }

  /// Keeps the delivery fee in sync with the admin-managed app settings.
  void syncDeliveryFee(double fee) {
    if (_deliveryFee == fee) return;
    _deliveryFee = fee;
    notifyListeners();
  }

  void setQuantity(String itemId, int quantity) {
    final current = _items[itemId];
    if (current == null) return;
    final q = quantity.clamp(0, 99);
    _items[itemId] = current.copyWith(
      quantity: q,
      ironRequested: q == 0 ? false : current.ironRequested,
      clearPhoto: q == 0,
    );
    notifyListeners();
  }

  void increment(String itemId) {
    final current = _items[itemId];
    if (current == null) return;
    setQuantity(itemId, current.quantity + 1);
  }

  void decrement(String itemId) {
    final current = _items[itemId];
    if (current == null || current.quantity == 0) return;
    setQuantity(itemId, current.quantity - 1);
  }

  void toggleIron(String itemId, bool value) {
    final current = _items[itemId];
    if (current == null) return;
    _items[itemId] = current.copyWith(ironRequested: value);
    notifyListeners();
  }

  void setPhoto(String itemId, XFile? photo) {
    final current = _items[itemId];
    if (current == null) return;
    _items[itemId] =
        current.copyWith(photo: photo, clearPhoto: photo == null);
    notifyListeners();
  }

  void clear() {
    for (final id in _items.keys.toList()) {
      _items[id] = CartItem(item: _items[id]!.item);
    }
    notifyListeners();
  }
}
