import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/catalog_item.dart';
import '../providers/cart_provider.dart';
import '../providers/catalog_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/how_it_works_step.dart';
import 'select_items_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _startOrder(BuildContext context) {
    context.read<CartProvider>().clear();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SelectItemsScreen()),
    );
  }

  void _openCategory(BuildContext context, CatalogItem item) {
    final cart = context.read<CartProvider>();
    if ((cart.items[item.id]?.quantity ?? 0) == 0) {
      cart.setQuantity(item.id, 1);
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SelectItemsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final catalog = context.watch<CatalogProvider>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text(
            l10n.appName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppTheme.purpleSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset('assets/images/logo_colored.png'),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.homeGreeting,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.homeWelcomeMessage,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _startOrder(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.purple,
                      foregroundColor: Colors.white,
                    ),
                    icon: Image.asset(
                      'assets/images/logo_white.png',
                      width: 20,
                      height: 20,
                    ),
                    label: Text(l10n.homeStartOrder),
                  ),
                ),
              ],
            ),
          ),
          if (catalog.items.isNotEmpty) ...[
            const SizedBox(height: 26),
            Text(
              l10n.homeCategoriesTitle,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 132,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: catalog.items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = catalog.items[index];
                  return _CategoryCard(
                    item: item,
                    onTap: () => _openCategory(context, item),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 26),
          Text(
            l10n.homeHowItWorks,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                HowItWorksStep(
                  number: 1,
                  title: l10n.howItWorksStep1Title,
                  description: l10n.howItWorksStep1Desc,
                ),
                HowItWorksStep(
                  number: 2,
                  title: l10n.howItWorksStep2Title,
                  description: l10n.howItWorksStep2Desc,
                ),
                HowItWorksStep(
                  number: 3,
                  title: l10n.howItWorksStep3Title,
                  description: l10n.howItWorksStep3Desc,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final CatalogItem item;
  final VoidCallback onTap;

  const _CategoryCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final imageUrl = item.imageUrl;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 104,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                height: 60,
                color: AppTheme.purpleSoft,
                child: imageUrl == null || imageUrl.isEmpty
                    ? const Icon(Icons.local_laundry_service,
                        color: AppTheme.purple)
                    : Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => const Icon(
                          Icons.local_laundry_service,
                          color: AppTheme.purple,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.localizedName(languageCode),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${item.washPrice.toStringAsFixed(0)} ${l10n.currency}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
