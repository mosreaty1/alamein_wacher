import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/cloth_item.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cloth_item_tile.dart';
import 'pickup_details_screen.dart';

class SelectItemsScreen extends StatelessWidget {
  const SelectItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.selectItemsTitle),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.selectItemsSubtitle,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              itemCount: catalog.length,
              itemBuilder: (context, index) {
                final type = catalog[index].type;
                final cartItem = cart.items[type]!;
                return ClothItemTile(
                  cartItem: cartItem,
                  onQuantityChanged: (q) =>
                      context.read<CartProvider>().setQuantity(type, q),
                  onIronChanged: (v) =>
                      context.read<CartProvider>().toggleIron(type, v),
                );
              },
            ),
          ),
          _BottomBar(cart: cart, l10n: l10n),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final CartProvider cart;
  final AppLocalizations l10n;

  const _BottomBar({required this.cart, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final hasItems = cart.selectedLines.isNotEmpty;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.itemsSelected(cart.totalPieces),
                    style: const TextStyle(fontSize: 12.5, color: Colors.grey),
                  ),
                  Text(
                    '${cart.subtotal.toStringAsFixed(0)} ${l10n.currency}',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: hasItems
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const PickupDetailsScreen(),
                        ),
                      );
                    }
                  : () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.noItemsSelectedError),
                          backgroundColor: AppTheme.primaryDark,
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: hasItems
                    ? AppTheme.primary
                    : Colors.grey.shade300,
                foregroundColor: hasItems ? Colors.white : Colors.grey.shade600,
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 16),
              ),
              child: Text(l10n.continueButton),
            ),
          ],
        ),
      ),
    );
  }
}
