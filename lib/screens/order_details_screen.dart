import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/order.dart';
import '../theme/app_theme.dart';
import '../widgets/order_status_chip.dart';

class OrderDetailsScreen extends StatelessWidget {
  final LaundryOrder order;

  const OrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final dateStr =
        DateFormat.yMMMd(l10n.localeName).add_jm().format(order.createdAt);
    final pickupDateStr =
        DateFormat.yMMMd(l10n.localeName).format(order.pickupDetails.date);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.orderDetailsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('#${order.id}',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800)),
                OrderStatusChip(status: order.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(l10n.placedOn(dateStr),
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5)),
            const SizedBox(height: 20),
            Text(l10n.itemsSectionTitle,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: order.items.map((line) {
                  final name = languageCode == 'ar' && line.nameAr.isNotEmpty
                      ? line.nameAr
                      : (line.nameEn.isNotEmpty ? line.nameEn : line.itemId);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        _PhotoThumb(
                            url: line.photoUrls.isNotEmpty
                                ? line.photoUrls.first
                                : null),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$name  ×${line.quantity}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 13.5),
                              ),
                              if (line.ironRequested)
                                Text(
                                  l10n.addIroning,
                                  style: TextStyle(
                                      color: AppTheme.accent,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          '${line.lineTotal.toStringAsFixed(0)} ${l10n.currency}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 22),
            Text(l10n.pickupInfoSectionTitle,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Row(Icons.person_outline, order.pickupDetails.fullName),
                  _Row(Icons.phone_outlined, order.pickupDetails.phone),
                  _Row(Icons.location_on_outlined,
                      '${order.pickupDetails.address}, ${order.pickupDetails.city}'),
                  _Row(Icons.calendar_today_outlined,
                      '$pickupDateStr  •  ${order.pickupDetails.timeSlot}'),
                  if (order.pickupDetails.notes.isNotEmpty)
                    _Row(Icons.notes_outlined, order.pickupDetails.notes),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _PriceRow(l10n.subtotal, order.subtotal, l10n.currency),
                  _PriceRow(l10n.deliveryFee, order.deliveryFee, l10n.currency),
                  if (order.isExpress)
                    _PriceRow(l10n.expressFee, order.expressFee, l10n.currency),
                  const Divider(height: 22),
                  _PriceRow(l10n.total, order.total, l10n.currency, bold: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  final String? url;

  const _PhotoThumb({required this.url});

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return const Icon(Icons.local_laundry_service,
          color: AppTheme.primary, size: 20);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url!,
        width: 28,
        height: 28,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) =>
            const Icon(Icons.local_laundry_service, color: AppTheme.primary, size: 20),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Row(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5))),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final double value;
  final String currency;
  final bool bold;

  const _PriceRow(this.label, this.value, this.currency, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 17 : 13.5,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: bold ? Colors.black87 : Colors.grey.shade700,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('${value.toStringAsFixed(0)} $currency', style: style),
        ],
      ),
    );
  }
}
