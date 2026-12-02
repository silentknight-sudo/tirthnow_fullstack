import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/chants.dart';
import '../data/japa_store.dart';
import 'chant_widgets.dart';

/// Jaap home: start the counter, browse chants, continue the last sadhana.
class ChantHubScreen extends ConsumerWidget {
  const ChantHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final japa = ref.watch(japaProvider);
    final lastId = japa.lastId;
    final last = lastId == null ? null : chantById(lastId);
    final day = DateTime.now().day;
    final popular = chants.where((c) => c.popular).toList();
    final recommended = popular[day % popular.length];
    return Scaffold(
      backgroundColor: TnColors.paper,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 230,
            backgroundColor: TnColors.navy,
            foregroundColor: Colors.white,
            title: Text(l.chantTitle, style: const TextStyle(color: Colors.white)),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  ChantArt(chant: chantById('hare-krishna'), radius: 0),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x330C1A30), Color(0xE60C1A30)],
                        stops: [0.3, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.chantGreeting,
                          style: const TextStyle(
                            fontFamily: 'Cormorant',
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          l.chantHubSub,
                          style: const TextStyle(color: TnColors.accentSoft, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            sliver: SliverList.list(
              children: [
                _CounterCta(onTap: () => context.push('/chant/c/${last?.id ?? 'radhe-radhe'}')),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _Tile(Icons.auto_awesome_rounded, l.chantAll, () => context.push('/chant/all')),
                    _Tile(Icons.bar_chart_rounded, l.chantMine, () => context.push('/chant/mine')),
                    _Tile(
                      Icons.favorite_border_rounded,
                      l.chantFavourites,
                      () => context.push('/chant/all?fav=1'),
                    ),
                    _Tile(
                      Icons.local_fire_department_rounded,
                      l.heroAarti,
                      () => context.push('/aarti'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _Stat(label: l.chantToday, value: '${japa.todayCount}'),
                    const SizedBox(width: 10),
                    _Stat(label: l.chantTotal, value: '${japa.totalCount}'),
                    const SizedBox(width: 10),
                    _Stat(label: l.chantStreakLabel, value: '${japa.streak}'),
                  ],
                ),
                if (last != null) ...[
                  _Title(l.chantContinue),
                  _ChantRow(chant: last, showProgress: true),
                ],
                _Title(l.chantRecommended),
                _ChantRow(chant: recommended, showProgress: false),
                _Title(l.chantPopular),
                for (final c in popular.where((c) => c.id != recommended.id).take(4))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ChantRow(chant: c, showProgress: false),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterCta extends StatelessWidget {
  const _CounterCta({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Material(
      color: TnColors.navy,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: TnColors.accentSoft.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 26,
                backgroundColor: Color(0x33E9A15F),
                child: Icon(
                  Icons.radio_button_checked_rounded,
                  color: TnColors.accentSoft,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.chantCounter,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      l.chantCounterSub,
                      style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const CircleAvatar(
                radius: 18,
                backgroundColor: TnColors.saffron,
                child: Icon(Icons.arrow_forward_rounded, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            height: 78,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: TnColors.line),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: TnColors.saffron),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: TnColors.navy,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: TnColors.navy),
          ),
          Text(label, style: const TextStyle(fontSize: 11, color: TnColors.muted)),
        ],
      ),
    ),
  );
}

/// One chant as a card row: art, mantra, deity, progress or a play arrow.
class _ChantRow extends ConsumerWidget {
  const _ChantRow({required this.chant, required this.showProgress});
  final Chant chant;
  final bool showProgress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = Localizations.localeOf(context).languageCode;
    final p = ref.watch(japaProvider).of(chant.id, chant.target);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/chant/c/${chant.id}'),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: TnColors.line),
          ),
          child: Row(
            children: [
              if (showProgress)
                ProgressBadge(count: p.count, target: p.target)
              else
                SizedBox(width: 58, height: 58, child: ChantArt(chant: chant, radius: 12)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chant.text.split('\n').first,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: TnColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      showProgress
                          ? context.l10n.chantProgress(p.target, p.count)
                          : chant.deityName(lang),
                      style: const TextStyle(fontSize: 12, color: TnColors.muted),
                    ),
                  ],
                ),
              ),
              const CircleAvatar(
                radius: 17,
                backgroundColor: TnColors.saffron,
                child: Icon(Icons.play_arrow_rounded, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );
}
