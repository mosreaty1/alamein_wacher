import 'pickup_details.dart';

enum OrderStatus { pending, inProgress, ready, delivered }

class OrderLineItem {
  final String itemId;
  final String nameEn;
  final String nameAr;
  final int quantity;
  final bool ironRequested;
  final double washPrice;
  final double ironPrice;
  final String? photoUrl;

  const OrderLineItem({
    required this.itemId,
    required this.nameEn,
    required this.nameAr,
    required this.quantity,
    required this.ironRequested,
    required this.washPrice,
    required this.ironPrice,
    this.photoUrl,
  });

  double get lineTotal =>
      (washPrice * quantity) + (ironRequested ? ironPrice * quantity : 0);

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'nameEn': nameEn,
        'nameAr': nameAr,
        'quantity': quantity,
        'ironRequested': ironRequested,
        'washPrice': washPrice,
        'ironPrice': ironPrice,
        'photoUrl': photoUrl,
      };

  factory OrderLineItem.fromJson(Map<String, dynamic> json) {
    return OrderLineItem(
      itemId: json['itemId'] as String? ?? json['type'] as String? ?? '',
      nameEn: json['nameEn'] as String? ?? '',
      nameAr: json['nameAr'] as String? ?? '',
      quantity: json['quantity'] as int,
      ironRequested: json['ironRequested'] as bool,
      washPrice: (json['washPrice'] as num).toDouble(),
      ironPrice: (json['ironPrice'] as num).toDouble(),
      photoUrl: json['photoUrl'] as String?,
    );
  }
}

class LaundryOrder {
  final String id;
  final List<OrderLineItem> items;
  final PickupDetails pickupDetails;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final DateTime createdAt;
  final OrderStatus status;
  final String userId;
  final String userEmail;

  const LaundryOrder({
    required this.id,
    required this.items,
    required this.pickupDetails,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.createdAt,
    required this.userId,
    required this.userEmail,
    this.status = OrderStatus.pending,
  });

  int get totalPieces => items.fold(0, (sum, i) => sum + i.quantity);

  Map<String, dynamic> toJson() => {
        'id': id,
        'items': items.map((e) => e.toJson()).toList(),
        'pickupDetails': pickupDetails.toJson(),
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'total': total,
        'createdAt': createdAt.toIso8601String(),
        'status': status.name,
        'userId': userId,
        'userEmail': userEmail,
      };

  factory LaundryOrder.fromJson(Map<String, dynamic> json) {
    return LaundryOrder(
      id: json['id'] as String,
      items: (json['items'] as List)
          .map((e) => OrderLineItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      pickupDetails:
          PickupDetails.fromJson(json['pickupDetails'] as Map<String, dynamic>),
      subtotal: (json['subtotal'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: OrderStatus.values.byName(json['status'] as String),
      userId: json['userId'] as String? ?? '',
      userEmail: json['userEmail'] as String? ?? '',
    );
  }
}
