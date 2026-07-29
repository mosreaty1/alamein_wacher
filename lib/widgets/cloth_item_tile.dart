import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import '../models/cart_item.dart';
import '../theme/app_theme.dart';

class ClothItemTile extends StatelessWidget {
  final CartItem cartItem;
  final ValueChanged<int> onQuantityChanged;
  final ValueChanged<bool> onIronChanged;
  final ValueChanged<int> onPhotoTap;

  const ClothItemTile({
    super.key,
    required this.cartItem,
    required this.onQuantityChanged,
    required this.onIronChanged,
    required this.onPhotoTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = cartItem.item;
    final selected = cartItem.quantity > 0;
    final languageCode = Localizations.localeOf(context).languageCode;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? AppTheme.primary : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ItemThumbnail(imageUrl: item.imageUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.localizedName(languageCode),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.washPrice} ${item.washPrice.toStringAsFixed(0)} ${l10n.currency}'
                      '${item.ironPrice > 0 ? '  •  ${l10n.ironPrice} ${item.ironPrice.toStringAsFixed(0)} ${l10n.currency}' : ''}',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                ),
              ),
              _QuantityStepper(
                quantity: cartItem.quantity,
                onChanged: onQuantityChanged,
              ),
            ],
          ),
          if (selected) ...[
            const Divider(height: 20),
            if (item.ironPrice > 0) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.addIroning,
                    style: const TextStyle(fontSize: 13.5),
                  ),
                  Switch(
                    value: cartItem.ironRequested,
                    activeTrackColor: AppTheme.primary,
                    onChanged: onIronChanged,
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
            _PhotoSlotsRow(
              photos: cartItem.photos,
              onSlotTap: onPhotoTap,
              l10n: l10n,
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemThumbnail extends StatelessWidget {
  final String? imageUrl;

  const _ItemThumbnail({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 46,
        height: 46,
        color: AppTheme.primary.withValues(alpha: 0.10),
        child: url == null || url.isEmpty
            ? const Icon(Icons.local_laundry_service, color: AppTheme.primary)
            : Image.network(
                url,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: (context, error, stack) => const Icon(
                  Icons.local_laundry_service,
                  color: AppTheme.primary,
                ),
              ),
      ),
    );
  }
}

class _PhotoSlotsRow extends StatelessWidget {
  final List<XFile?> photos;
  final ValueChanged<int> onSlotTap;
  final AppLocalizations l10n;

  const _PhotoSlotsRow({
    required this.photos,
    required this.onSlotTap,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final complete = photos.every((p) => p != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.photosRequiredLabel(photos.length),
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(photos.length, (index) {
            return _PhotoSlot(
              photo: photos[index],
              onTap: () => onSlotTap(index),
            );
          }),
        ),
        if (!complete) ...[
          const SizedBox(height: 6),
          Text(
            l10n.photosRequiredError,
            style: TextStyle(
                color: Theme.of(context).colorScheme.error, fontSize: 11.5),
          ),
        ],
      ],
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  final XFile? photo;
  final VoidCallback onTap;

  const _PhotoSlot({required this.photo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final localPhoto = photo;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: localPhoto == null
                ? Colors.grey.shade300
                : AppTheme.primary,
          ),
        ),
        child: localPhoto == null
            ? Icon(Icons.add_a_photo_outlined,
                size: 18, color: Colors.grey.shade500)
            : ClipRRect(
                borderRadius: BorderRadius.circular(9),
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
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onChanged;

  const _QuantityStepper({required this.quantity, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepperButton(
          icon: Icons.remove,
          onTap: quantity > 0 ? () => onChanged(quantity - 1) : null,
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
        _StepperButton(
          icon: Icons.add,
          onTap: () => onChanged(quantity + 1),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled
              ? AppTheme.primary.withValues(alpha: 0.12)
              : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? AppTheme.primary : Colors.grey.shade400,
        ),
      ),
    );
  }
}
