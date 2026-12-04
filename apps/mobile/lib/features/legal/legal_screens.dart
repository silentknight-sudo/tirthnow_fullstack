import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import 'legal_texts.dart';

/// Public copy of each policy on the website (used in the Play listing and Data Safety form).
String legalUrl(String doc) => 'https://tirthnow.com/legal/$doc/';

/// Policies, grievance contact, account deletion info and open-source licences.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = <(IconData, String)>[
      (Icons.privacy_tip_outlined, 'privacy'),
      (Icons.description_outlined, 'terms'),
      (Icons.currency_rupee_rounded, 'refund'),
      (Icons.support_agent_rounded, 'grievance'),
      (Icons.delete_outline_rounded, 'deletion'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.legalTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (icon, key) in items)
            Card(
              child: ListTile(
                leading: Icon(icon, color: TnColors.saffron),
                title: Text(legalDocs[key]!.title),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/legal/$key'),
              ),
            ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.code_rounded, color: TnColors.saffron),
              title: Text(l.legalLicences),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showLicensePage(context: context, applicationName: 'TirthNow'),
            ),
          ),
          const SizedBox(height: 12),
          Text(l.legalNotAffiliated, style: const TextStyle(color: TnColors.muted, fontSize: 12.5)),
        ],
      ),
    );
  }
}

class LegalDocScreen extends StatelessWidget {
  const LegalDocScreen({required this.docKey, super.key});
  final String docKey;

  @override
  Widget build(BuildContext context) {
    final d = legalDocs[docKey] ?? legalDocs['privacy']!;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(d.title),
        actions: [
          IconButton(
            tooltip: legalUrl(docKey),
            icon: const Icon(Icons.open_in_new_rounded),
            onPressed: () =>
                launchUrl(Uri.parse(legalUrl(docKey)), mode: LaunchMode.externalApplication),
          ),
        ],
      ),
      body: SelectionArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
          children: [
            Text(
              context.l10n.legalUpdated(legalUpdated),
              style: const TextStyle(color: TnColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Text(d.intro, style: t.bodyMedium),
            for (final s in d.sections) ...[
              const SizedBox(height: 18),
              Text(s.heading, style: t.titleMedium),
              const SizedBox(height: 6),
              for (final p in s.paragraphs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (s.paragraphs.length > 1)
                        const Padding(
                          padding: EdgeInsets.only(top: 7, right: 8),
                          child: CircleAvatar(radius: 2.5, backgroundColor: TnColors.saffron),
                        ),
                      Expanded(child: Text(p, style: t.bodyMedium)),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Small grey notice used under SOS, the AI Guide, temple pages and pandit bookings.
class Disclaimer extends StatelessWidget {
  const Disclaimer(this.text, {super.key, this.dark = false});
  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 15, color: dark ? Colors.white60 : TnColors.muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 11.5, color: dark ? Colors.white60 : TnColors.muted),
          ),
        ),
      ],
    ),
  );
}
