import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/cart_provider.dart';
import '../providers/catalog_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cloth_item_tile.dart';
import 'pickup_details_screen.dart';

class SelectItemsScreen extends StatelessWidget {
  const SelectItemsScreen({super.key});

  Future<void> _pickPhoto(
      BuildContext context, String itemId, int index, bool hasPhoto) async {
    final l10n = AppLocalizations.of(context);
    final source = await showModalBottomSheet<_PhotoAction>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Text(l10n.photoSourceTitle,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: AppTheme.primary),
              title: Text(l10n.photoSourceCamera),
              onTap: () => Navigator.pop(sheetContext, _PhotoAction.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppTheme.primary),
              title: Text(l10n.photoSourceGallery),
              onTap: () => Navigator.pop(sheetContext, _PhotoAction.gallery),
            ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: Text(l10n.photoSourceRemove,
                    style: const TextStyle(color: Colors.redAccent)),
                onTap: () => Navigator.pop(sheetContext, _PhotoAction.remove),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (source == null || !context.mounted) return;
    final cart = context.read<CartProvider>();

    if (source == _PhotoAction.remove) {
      cart.setPhotoAt(itemId, index, null);
      return;
    }

    final picked = await ImagePicker().pickImage(
      source: source == _PhotoAction.camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked != null) {
      cart.setPhotoAt(itemId, index, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cart = context.watch<CartProvider>();
    final catalog = context.watch<CatalogProvider>();
    final catalogItems = catalog.items;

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
            child: catalog.loading
                ? const Center(child: CircularProgressIndicator())
                : catalogItems.isEmpty
                    ? _EmptyCatalog(l10n: l10n)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                        itemCount: catalogItems.length,
                        itemBuilder: (context, index) {
                          final itemId = catalogItems[index].id;
                          final cartItem = cart.items[itemId];
                          if (cartItem == null) return const SizedBox.shrink();
                          return ClothItemTile(
                            cartItem: cartItem,
                            onQuantityChanged: (q) =>
                                context.read<CartProvider>().setQuantity(itemId, q),
                            onIronChanged: (v) =>
                                context.read<CartProvider>().toggleIron(itemId, v),
                            onPhotoTap: (index) => _pickPhoto(
                                context,
                                itemId,
                                index,
                                cartItem.photos[index] != null),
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

class _EmptyCatalog extends StatelessWidget {
  final AppLocalizations l10n;

  const _EmptyCatalog({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_laundry_service_outlined,
                size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              l10n.noCatalogItemsTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.noCatalogItemsDesc,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

enum _PhotoAction { camera, gallery, remove }

class _BottomBar extends StatelessWidget {
  final CartProvider cart;
  final AppLocalizations l10n;

  const _BottomBar({required this.cart, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final hasItems = cart.selectedLines.isNotEmpty;
    final canContinue = hasItems && cart.allPhotosComplete;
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
              onPressed: canContinue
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
                          content: Text(!hasItems
                              ? l10n.noItemsSelectedError
                              : l10n.photosRequiredError),
                          backgroundColor: AppTheme.primaryDark,
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor:
                    canContinue ? AppTheme.primary : Colors.grey.shade600,
                side: BorderSide(
                  color: canContinue ? AppTheme.primary : Colors.grey.shade300,
                  width: 1.5,
                ),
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
