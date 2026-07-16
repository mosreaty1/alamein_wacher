import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/how_it_works_step.dart';
import '../widgets/service_card.dart';
import 'select_items_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _startOrder(BuildContext context) {
    context.read<CartProvider>().clear();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SelectItemsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text(
            l10n.appName,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeGreeting,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.homeWelcomeMessage,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _startOrder(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryDark,
                    ),
                    icon: const Icon(Icons.local_laundry_service),
                    label: Text(l10n.homeStartOrder),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            l10n.homeOurServices,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: [
              ServiceCard(
                icon: Icons.local_laundry_service,
                title: l10n.serviceWashTitle,
                description: l10n.serviceWashDesc,
                color: AppTheme.primary,
              ),
              ServiceCard(
                icon: Icons.iron,
                title: l10n.serviceIronTitle,
                description: l10n.serviceIronDesc,
                color: AppTheme.accent,
              ),
              ServiceCard(
                icon: Icons.dry_cleaning,
                title: l10n.serviceWashIronTitle,
                description: l10n.serviceWashIronDesc,
                color: const Color(0xFF7C6BE0),
              ),
              ServiceCard(
                icon: Icons.delivery_dining,
                title: l10n.serviceDeliveryTitle,
                description: l10n.serviceDeliveryDesc,
                color: const Color(0xFFE0577C),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text(
            l10n.homeHowItWorks,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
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
