import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_models.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../auth/data/session_controller.dart';
import '../coupons/coupons_screen.dart';
import '../growth/analytics_screen.dart';
import '../growth/marketing_screen.dart';
import '../growth/support_screen.dart';
import '../onboarding/documents_screen.dart';
import '../pandit/pandit_profile.dart';
import '../pandit/sankalp_mantras_screen.dart';
import '../shared/partner_ui.dart';
import '../shared/signature.dart';
import 'reviews_screen.dart';

/// Coupons, reviews, business profile, language, sign out.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({required this.vendor, super.key});

  final VendorResponse vendor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final svc = serviceFor(vendor.type);
    final lang = ref.watch(localeProvider).languageCode;
    final (statusText, _) = switch (vendor.status) {
      'active' => (l.statusActive, TnColors.success),
      'kyc_pending' => (l.statusPending, TnColors.accent),
      'kyc_rejected' => (l.statusRejected, TnColors.sos),
      'suspended' => (l.statusSuspended, TnColors.sos),
      _ => (l.statusDraft, TnColors.muted),
    };
    void open(Widget page) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          DuskHeader(
            title: l.account,
            subtitle: l.settings,
            bottom: Row(
              children: [
                ArchFrame(image: AssetImage(svc.image), width: 66, height: 82),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vendor.displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        vendor.legalName,
                        style: const TextStyle(color: Dusk.text2, fontSize: 12.5),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          Pill(svc.title(l), color: PColors.gold, icon: svc.icon),
                          Pill(
                            statusText,
                            color: const Color(0xFF7BE0A5),
                            icon: Icons.verified_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                if (vendor.type == 'pandit')
                  _Tile(
                    icon: Icons.self_improvement_rounded,
                    title: l.pandProfile,
                    subtitle: vendor.panditProfile == null
                        ? l.pandProfileSub
                        : '${l.pandYearsShort('${vendor.panditProfile!.experienceYears}')} · ${vendor.panditProfile!.languages.map(panditLanguageName).join(', ')}',
                    onTap: () => open(PanditProfileScreen(vendor: vendor)),
                  ),
                if (vendor.type == 'pandit' || vendor.type == 'experience')
                  _Tile(
                    icon: Icons.menu_book_rounded,
                    title: l.skTitle,
                    subtitle: l.skSub,
                    onTap: () => open(SankalpMantrasScreen(vendorId: vendor.id)),
                  ),
                _Tile(
                  icon: Icons.insights_rounded,
                  title: l.analytics,
                  subtitle: l.businessAnalytics,
                  onTap: () => open(AnalyticsScreen(vendor: vendor)),
                ),
                _Tile(
                  icon: Icons.campaign_rounded,
                  title: l.marketing,
                  subtitle: l.festivalCampaignSub,
                  onTap: () => open(MarketingScreen(vendor: vendor)),
                ),
                _Tile(
                  icon: Icons.local_offer_rounded,
                  title: l.coupons,
                  subtitle: l.couponsSub,
                  onTap: () => open(CouponsScreen(vendorId: vendor.id)),
                ),
                _Tile(
                  icon: Icons.star_rounded,
                  title: l.reviews,
                  subtitle: l.ratings,
                  onTap: () => open(ReviewsScreen(vendorId: vendor.id)),
                ),
                _Tile(
                  icon: Icons.badge_rounded,
                  title: l.kycStatus,
                  subtitle: [
                    if (vendor.pan != null) 'PAN ${vendor.pan}',
                    if (vendor.gstin != null) 'GSTIN ${vendor.gstin}',
                    '${vendor.kycDocuments.length} ✓',
                  ].join(' · '),
                  onTap: () => open(const DocumentsScreen()),
                ),
                _Tile(
                  icon: Icons.translate_rounded,
                  title: l.switchLanguage,
                  subtitle: lang == 'hi' ? 'हिंदी' : 'English',
                  onTap: () => ref.read(localeProvider.notifier).set(lang == 'hi' ? 'en' : 'hi'),
                ),
                _Tile(
                  icon: Icons.support_agent_rounded,
                  title: l.support,
                  subtitle: l.howHelp,
                  onTap: () => open(const SupportScreen()),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => ref.read(sessionProvider.notifier).signOut(),
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(l.signOut),
                  style: OutlinedButton.styleFrom(foregroundColor: TnColors.sos),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.subtitle, this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: PanelCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: PColors.violet),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(subtitle, style: const TextStyle(color: TnColors.muted, fontSize: 12.5)),
              ],
            ),
          ),
          if (onTap != null) const Icon(Icons.chevron_right_rounded, color: TnColors.muted),
        ],
      ),
    ),
  );
}
