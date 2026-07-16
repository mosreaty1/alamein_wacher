import 'app_localizations.dart';
import '../models/cloth_item.dart';
import '../models/order.dart';

extension ClothItemTypeLabel on ClothItemType {
  String label(AppLocalizations l10n) {
    switch (this) {
      case ClothItemType.shirt:
        return l10n.itemShirt;
      case ClothItemType.tshirt:
        return l10n.itemTShirt;
      case ClothItemType.pants:
        return l10n.itemPants;
      case ClothItemType.dress:
        return l10n.itemDress;
      case ClothItemType.thobeAbaya:
        return l10n.itemThobeAbaya;
      case ClothItemType.jacket:
        return l10n.itemJacket;
      case ClothItemType.bedsheet:
        return l10n.itemBedsheet;
      case ClothItemType.towel:
        return l10n.itemTowel;
      case ClothItemType.suit:
        return l10n.itemSuit;
      case ClothItemType.blanket:
        return l10n.itemBlanket;
      case ClothItemType.other:
        return l10n.itemOther;
    }
  }
}

extension OrderStatusLabel on OrderStatus {
  String label(AppLocalizations l10n) {
    switch (this) {
      case OrderStatus.pending:
        return l10n.orderStatusPending;
      case OrderStatus.inProgress:
        return l10n.orderStatusInProgress;
      case OrderStatus.ready:
        return l10n.orderStatusReady;
      case OrderStatus.delivered:
        return l10n.orderStatusDelivered;
    }
  }
}
