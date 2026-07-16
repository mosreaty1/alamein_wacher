import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/localization_helpers.dart';
import '../models/order.dart';

class OrderStatusChip extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusChip({super.key, required this.status});

  Color get _color {
    switch (status) {
      case OrderStatus.pending:
        return const Color(0xFFFF9F45);
      case OrderStatus.inProgress:
        return const Color(0xFF3B82F6);
      case OrderStatus.ready:
        return const Color(0xFF7C6BE0);
      case OrderStatus.delivered:
        return const Color(0xFF22A06B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label(l10n),
        style: TextStyle(
          color: _color,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
