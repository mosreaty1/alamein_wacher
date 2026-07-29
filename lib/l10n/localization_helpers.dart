import 'app_localizations.dart';
import '../models/order.dart';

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
