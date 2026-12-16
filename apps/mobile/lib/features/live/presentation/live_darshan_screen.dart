import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/live_darshan.dart';

/// Opens the channel in the YouTube app (fallback from the in-app player).
Future<void> openLiveChannel(LiveChannel c) =>
    launchUrl(Uri.parse(c.url), mode: LaunchMode.externalApplication);

/// Live aarti and darshan from Braj temples' own YouTube channels.
class LiveDarshanScreen extends StatelessWidget {
  const LiveDarshanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      backgroundColor: TnColors.paper,
      appBar: AppBar(title: Text(l.liveTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l.liveSub, style: const TextStyle(color: TnColors.muted)),
          const SizedBox(height: 14),
          for (final c in liveChannels) _LiveCard(c: c, lang: lang),
          const SizedBox(height: 8),
          Text(l.liveNote, style: const TextStyle(color: TnColors.muted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _LiveCard extends StatelessWidget {
  const _LiveCard({required this.c, required this.lang});
  final LiveChannel c;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: TnColors.card,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/live/${c.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Image.asset(c.image, height: 160, width: double.infinity, fit: BoxFit.cover),
                  const Positioned(left: 12, top: 12, child: LivePill()),
                  const Positioned.fill(
                    child: Center(
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: Color(0xCCB3261E),
                        child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name(lang),
                      style: const TextStyle(
                        fontFamily: 'Cormorant',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: TnColors.navy,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            c.place(lang),
                            style: const TextStyle(color: TnColors.muted, fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: TnColors.sos,
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: () => context.push('/live/${c.id}'),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: Text(l.liveWatch),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LivePill extends StatelessWidget {
  const LivePill({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: TnColors.sos, borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.circle, size: 8, color: Colors.white),
        const SizedBox(width: 4),
        Text(
          context.l10n.liveBadge,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ],
    ),
  );
}

/// Home banner that opens [LiveDarshanScreen].
class LiveAartiBanner extends StatelessWidget {
  const LiveAartiBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Material(
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/live'),
          child: Ink(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [TnColors.night, TnColors.navy]),
            ),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                SizedBox(
                  width: 84,
                  height: 44,
                  child: Stack(
                    children: [
                      for (var i = 0; i < liveChannels.length; i++)
                        Positioned(
                          left: i * 20.0,
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.white,
                            child: CircleAvatar(
                              radius: 20,
                              backgroundImage: AssetImage(liveChannels[i].image),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const LivePill(),
                      const SizedBox(height: 4),
                      Text(
                        l.liveBannerTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l.liveBannerSub,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
