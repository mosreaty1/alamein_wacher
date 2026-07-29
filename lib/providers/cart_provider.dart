import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/cart_item.dart';
import '../models/catalog_item.dart';

class CartProvider extends ChangeNotifier {
  double _deliveryFee = 0;
  double _expressFee = 0;
  bool _isExpress = false;

  Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => _items;
  double get deliveryFee => _deliveryFee;
  double get expressFee => _expressFee;
  bool get isExpress => _isExpress;

  List<CartItem> get selectedLines =>
      _items.values.where((c) => c.quantity > 0).toList();

  int get totalPieces => _items.values.fold(0, (sum, c) => sum + c.quantity);

  bool get allPhotosComplete =>
      selectedLines.every((line) => line.photosComplete);

  double get subtotal =>
      _items.values.fold(0.0, (sum, c) => sum + c.lineTotal);

  double get total {
    if (selectedLines.isEmpty) return 0;
    return subtotal + _deliveryFee + (_isExpress ? _expressFee : 0);
  }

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
        photos: existing?.photos ?? const [],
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

  /// Keeps the express-delivery surcharge in sync with the admin-managed
  /// app settings.
  void syncExpressFee(double fee) {
    if (_expressFee == fee) return;
    _expressFee = fee;
    notifyListeners();
  }

  void setExpress(bool value) {
    if (_isExpress == value) return;
    _isExpress = value;
    notifyListeners();
  }

  void setQuantity(String itemId, int quantity) {
    final current = _items[itemId];
    if (current == null) return;
    final q = quantity.clamp(0, 99);
    _items[itemId] = current.copyWith(
      quantity: q,
      ironRequested: q == 0 ? false : current.ironRequested,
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

  void setPhotoAt(String itemId, int index, XFile? photo) {
    final current = _items[itemId];
    if (current == null || index < 0 || index >= current.photos.length) {
      return;
    }
    final updatedPhotos = List<XFile?>.of(current.photos);
    updatedPhotos[index] = photo;
    _items[itemId] = current.copyWith(photos: updatedPhotos);
    notifyListeners();
  }

  void clear() {
    _isExpress = false;
    for (final id in _items.keys.toList()) {
      _items[id] = CartItem(item: _items[id]!.item);
    }
    notifyListeners();
  }
}
