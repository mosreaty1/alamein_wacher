import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/settings_provider.dart';

/// Admin-triggered full-screen takeover. Shown instead of the app whenever
/// settings/app.popupEnabled is true, regardless of what screen the user was
/// on — used for maintenance notices, announcements, or forced updates.
class AppPopupScreen extends StatelessWidget {
  const AppPopupScreen({super.key});

  Future<void> _openLink(BuildContext context, String link) async {
    final uri = Uri.tryParse(link);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Nothing sensible to do here — the popup has no other affordance.
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final text = settings.popupText;
    final buttonText = settings.popupButtonText;
    final buttonLink = settings.popupButtonLink;
    final hasButton = buttonText.trim().isNotEmpty && buttonLink.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/logo_colored.png',
                    width: 140,
                    height: 140,
                  ),
                  if (text.trim().isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, height: 1.4),
                    ),
                  ],
                  if (hasButton) ...[
                    const SizedBox(height: 26),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _openLink(context, buttonLink),
                        child: Text(buttonText),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
