import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/cart_provider.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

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
                  decoration: const BoxDecoration(
                    color: AppTheme.purpleSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_laundry_service,
                    color: AppTheme.purple,
                  ),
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
                    icon: const Icon(Icons.local_laundry_service),
                    label: Text(l10n.homeStartOrder),
                  ),
                ),
              ],
            ),
          ),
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
