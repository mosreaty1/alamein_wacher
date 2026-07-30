import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';

String _sanitizePhone(String value) => value.replaceAll(RegExp(r'[^0-9]'), '');

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _openLink(BuildContext context, Uri uri) async {
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        _showLaunchError(context);
      }
    } catch (_) {
      if (context.mounted) _showLaunchError(context);
    }
  }

  void _showLaunchError(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.settingsContactLaunchError)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeProvider = context.watch<LocaleProvider>();
    final isArabic = localeProvider.locale.languageCode == 'ar';
    final authProvider = context.watch<AuthProvider>();
    final profile = authProvider.profile;
    final settings = context.watch<SettingsProvider>();
    final whatsapp = settings.supportWhatsapp.trim();
    final callNumber = settings.supportCallNumber.trim();
    final facebookUrl = settings.supportFacebookUrl.trim();
    final hasAnyContact =
        whatsapp.isNotEmpty || callNumber.isNotEmpty || facebookUrl.isNotEmpty;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text(
            l10n.settingsTitle,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 20),
          _SectionCard(
            title: l10n.settingsAccount,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage:
                      profile?.photoUrl != null ? NetworkImage(profile!.photoUrl!) : null,
                  child: profile?.photoUrl == null
                      ? const Icon(Icons.person, size: 22)
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile?.fullName ?? '',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                      ),
                      Text(
                        profile?.email ?? '',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => context.read<AuthProvider>().signOut(),
                  child: Text(l10n.settingsSignOut),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: l10n.settingsLanguage,
            child: Row(
              children: [
                Expanded(
                  child: _LanguageOption(
                    label: l10n.settingsLanguageEnglish,
                    selected: !isArabic,
                    onTap: () => context
                        .read<LocaleProvider>()
                        .setLocale(const Locale('en')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LanguageOption(
                    label: l10n.settingsLanguageArabic,
                    selected: isArabic,
                    onTap: () => context
                        .read<LocaleProvider>()
                        .setLocale(const Locale('ar')),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: l10n.settingsContact,
            child: hasAnyContact
                ? Column(
                    children: [
                      if (whatsapp.isNotEmpty)
                        _ContactRow(
                          icon: Icons.chat_bubble_outline,
                          label: l10n.settingsContactWhatsapp,
                          onTap: () => _openLink(
                            context,
                            Uri.parse('https://wa.me/${_sanitizePhone(whatsapp)}'),
                          ),
                        ),
                      if (callNumber.isNotEmpty)
                        _ContactRow(
                          icon: Icons.call_outlined,
                          label: l10n.settingsContactCall,
                          onTap: () => _openLink(
                            context,
                            Uri(scheme: 'tel', path: _sanitizePhone(callNumber)),
                          ),
                        ),
                      if (facebookUrl.isNotEmpty)
                        _ContactRow(
                          icon: Icons.facebook_outlined,
                          label: l10n.settingsContactFacebook,
                          onTap: () {
                            final uri = Uri.tryParse(facebookUrl);
                            if (uri != null) _openLink(context, uri);
                          },
                        ),
                    ],
                  )
                : Text(
                    l10n.settingsContactUnavailable,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13.5),
                  ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: l10n.settingsAbout,
            child: Text(
              l10n.settingsAboutDesc,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13.5),
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: l10n.settingsVersion,
            child: const Text('1.0.0'),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
