import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/pickup_details.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import 'confirmation_screen.dart';

class OrderSummaryScreen extends StatefulWidget {
  final PickupDetails pickupDetails;

  const OrderSummaryScreen({super.key, required this.pickupDetails});

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  bool _placing = false;

  Future<void> _placeOrder(BuildContext context) async {
    final cart = context.read<CartProvider>();
    final ordersProvider = context.read<OrdersProvider>();
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.user;

    setState(() => _placing = true);

    final order = await ordersProvider.placeOrder(
      cartLines: cart.selectedLines,
      pickupDetails: widget.pickupDetails,
      subtotal: cart.subtotal,
      deliveryFee: cart.deliveryFee,
      isExpress: cart.isExpress,
      expressFee: cart.expressFee,
      total: cart.total,
      userId: user?.uid ?? '',
      userEmail: user?.email ?? '',
    );

    unawaited(authProvider.savePickupDetails(
      fullName: widget.pickupDetails.fullName,
      phone: widget.pickupDetails.phone,
      address: widget.pickupDetails.address,
      city: widget.pickupDetails.city,
    ));

    cart.clear();

    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => ConfirmationScreen(order: order)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cart = context.watch<CartProvider>();
    final languageCode = Localizations.localeOf(context).languageCode;
    final dateStr =
        DateFormat.yMMMd(l10n.localeName).format(widget.pickupDetails.date);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.orderSummaryTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          children: [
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
                children: cart.selectedLines.map((line) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        _LineThumb(
                          imageUrl: line.item.imageUrl,
                          photo: line.photos.isNotEmpty ? line.photos.first : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${line.item.localizedName(languageCode)}  ×${line.quantity}',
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
                  _InfoRow(icon: Icons.person_outline, text: widget.pickupDetails.fullName),
                  _InfoRow(icon: Icons.phone_outlined, text: widget.pickupDetails.phone),
                  _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: '${widget.pickupDetails.address}, ${widget.pickupDetails.city}'),
                  _InfoRow(
                      icon: Icons.calendar_today_outlined,
                      text: '$dateStr  •  ${widget.pickupDetails.timeSlot}'),
                  if (widget.pickupDetails.notes.isNotEmpty)
                    _InfoRow(
                        icon: Icons.notes_outlined, text: widget.pickupDetails.notes),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(l10n.deliveryOptionsTitle,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _DeliverySpeedOption(
              title: l10n.deliveryStandardTitle,
              description: l10n.deliveryStandardDesc,
              selected: !cart.isExpress,
              onTap: () => context.read<CartProvider>().setExpress(false),
            ),
            const SizedBox(height: 10),
            _DeliverySpeedOption(
              title: l10n.deliveryExpressTitle,
              description:
                  '${l10n.deliveryExpressDesc} • +${cart.expressFee.toStringAsFixed(0)} ${l10n.currency}',
              selected: cart.isExpress,
              onTap: () => context.read<CartProvider>().setExpress(true),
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
                  _PriceRow(
                      label: l10n.subtotal,
                      value: cart.subtotal,
                      currency: l10n.currency),
                  _PriceRow(
                      label: l10n.deliveryFee,
                      value: cart.deliveryFee,
                      currency: l10n.currency),
                  if (cart.isExpress)
                    _PriceRow(
                        label: l10n.expressFee,
                        value: cart.expressFee,
                        currency: l10n.currency),
                  const Divider(height: 22),
                  _PriceRow(
                      label: l10n.total,
                      value: cart.total,
                      currency: l10n.currency,
                      bold: true),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _placing ? null : () => _placeOrder(context),
              child: _placing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(AppTheme.primary),
                      ),
                    )
                  : Text(l10n.placeOrder),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _DeliverySpeedOption extends StatelessWidget {
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  const _DeliverySpeedOption({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppTheme.purple : Colors.grey.shade200,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? AppTheme.purple : Colors.grey.shade400,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style:
                        TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LineThumb extends StatelessWidget {
  final String? imageUrl;
  final XFile? photo;

  const _LineThumb({required this.imageUrl, required this.photo});

  @override
  Widget build(BuildContext context) {
    final localPhoto = photo;
    if (localPhoto != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 28,
          height: 28,
          child: FutureBuilder<Uint8List>(
            future: localPhoto.readAsBytes(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Container(color: Colors.grey.shade100);
              }
              return Image.memory(snapshot.data!, fit: BoxFit.cover);
            },
          ),
        ),
      );
    }
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrl!,
          width: 28,
          height: 28,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) =>
              const Icon(Icons.local_laundry_service, color: AppTheme.primary, size: 20),
        ),
      );
    }
    return const Icon(Icons.local_laundry_service, color: AppTheme.primary, size: 20);
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13.5)),
          ),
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

  const _PriceRow({
    required this.label,
    required this.value,
    required this.currency,
    this.bold = false,
  });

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
