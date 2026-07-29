import 'package:image_picker/image_picker.dart';

import 'catalog_item.dart';

class CartItem {
  final CatalogItem item;
  final int quantity;
  final bool ironRequested;
  final XFile? photo;

  const CartItem({
    required this.item,
    this.quantity = 0,
    this.ironRequested = false,
    this.photo,
  });

  double get lineTotal {
    final washTotal = item.washPrice * quantity;
    final ironTotal = ironRequested ? item.ironPrice * quantity : 0;
    return washTotal + ironTotal;
  }

  CartItem copyWith({
    int? quantity,
    bool? ironRequested,
    XFile? photo,
    bool clearPhoto = false,
  }) {
    return CartItem(
      item: item,
      quantity: quantity ?? this.quantity,
      ironRequested: ironRequested ?? this.ironRequested,
      photo: clearPhoto ? null : (photo ?? this.photo),
    );
  }
}
