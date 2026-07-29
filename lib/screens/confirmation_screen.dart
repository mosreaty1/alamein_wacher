import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/order.dart';
import '../theme/app_theme.dart';
import 'root_shell.dart';

class ConfirmationScreen extends StatelessWidget {
  final LaundryOrder order;

  const ConfirmationScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle,
                    color: AppTheme.primary, size: 64),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.orderConfirmedTitle,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.orderConfirmedMessage,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(l10n.orderNumber,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      '#${order.id}',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                order.isExpress ? l10n.orderEtaExpress : l10n.orderEtaStandard,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppTheme.purple,
                    fontSize: 13,
                    fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const RootShell(initialIndex: 0),
                      ),
                      (route) => false,
                    );
                  },
                  child: Text(l10n.backToHome),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const RootShell(initialIndex: 2),
                      ),
                      (route) => false,
                    );
                  },
                  child: Text(l10n.viewMyOrders),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
