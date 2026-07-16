import 'cloth_item.dart';

class CartItem {
  final ClothItem item;
  final int quantity;
  final bool ironRequested;

  const CartItem({
    required this.item,
    this.quantity = 0,
    this.ironRequested = false,
  });

  double get lineTotal {
    final washTotal = item.washPrice * quantity;
    final ironTotal = ironRequested ? item.ironPrice * quantity : 0;
    return washTotal + ironTotal;
  }

  CartItem copyWith({int? quantity, bool? ironRequested}) {
    return CartItem(
      item: item,
      quantity: quantity ?? this.quantity,
      ironRequested: ironRequested ?? this.ironRequested,
    );
  }
}
