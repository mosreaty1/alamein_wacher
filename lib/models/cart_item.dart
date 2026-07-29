import 'package:image_picker/image_picker.dart';

import 'catalog_item.dart';

class CartItem {
  final CatalogItem item;
  final int quantity;
  final bool ironRequested;

  /// One required photo per selected unit — always kept the same length as
  /// [quantity] by [copyWith] whenever quantity changes.
  final List<XFile?> photos;

  const CartItem({
    required this.item,
    this.quantity = 0,
    this.ironRequested = false,
    this.photos = const [],
  });

  bool get photosComplete =>
      photos.length == quantity && photos.every((p) => p != null);

  double get lineTotal {
    final washTotal = item.washPrice * quantity;
    final ironTotal = ironRequested ? item.ironPrice * quantity : 0;
    return washTotal + ironTotal;
  }

  CartItem copyWith({
    int? quantity,
    bool? ironRequested,
    List<XFile?>? photos,
  }) {
    final newQuantity = quantity ?? this.quantity;
    var newPhotos = photos ?? this.photos;
    if (newPhotos.length != newQuantity) {
      newPhotos = List<XFile?>.generate(
        newQuantity,
        (i) => i < newPhotos.length ? newPhotos[i] : null,
      );
    }
    return CartItem(
      item: item,
      quantity: newQuantity,
      ironRequested: ironRequested ?? this.ironRequested,
      photos: newPhotos,
    );
  }
}
