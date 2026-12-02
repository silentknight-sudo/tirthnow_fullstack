import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/chants.dart';
import '../data/japa_store.dart';
import 'chant_widgets.dart';

/// Jaap history: today, streak, last 7 days and totals per chant.
class MyJapaScreen extends ConsumerWidget {
  const MyJapaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final japa = ref.watch(japaProvider);
    final now = DateTime.now();
    final days = [for (var i = 6; i >= 0; i--) now.subtract(Duration(days: i))];
    final counts = [for (final d in days) japa.daily[JapaState.dayKey(d)] ?? 0];
    final peak = counts.fold<int>(1, (m, v) => v > m ? v : m);
    final done = chants.where((c) => (japa.progress[c.id]?.total ?? 0) > 0).toList()
      ..sort((a, b) => japa.progress[b.id]!.total.compareTo(japa.progress[a.id]!.total));
    const wd = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Scaffold(
      backgroundColor: TnColors.paper,
      appBar: AppBar(title: Text(l.chantMine)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: TnColors.navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                _Big(label: l.chantToday, value: '${japa.todayCount}'),
                _Big(label: l.chantStreakLabel, value: '${japa.streak}'),
                _Big(label: l.chantTotal, value: '${japa.totalCount}'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(l.chantLast7, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Container(
            height: 150,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: TnColors.line),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${counts[i]}',
                          style: const TextStyle(fontSize: 10, color: TnColors.muted),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 18,
                          height: 4 + 80 * counts[i] / peak,
                          decoration: BoxDecoration(
                            color: i == 6
                                ? TnColors.saffron
                                : TnColors.accentSoft.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          wd[days[i].weekday - 1],
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (done.isEmpty)
            EmptyState(icon: Icons.self_improvement_rounded, message: l.chantNoJapa)
          else
            for (final c in done)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: TnColors.line),
                  ),
                  leading: SizedBox(width: 46, height: 46, child: ChantArt(chant: c, radius: 10)),
                  title: Text(
                    c.text.split('\n').first,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${c.deityName(lang)} · ${l.chantMalas(japa.progress[c.id]!.malas)}',
                  ),
                  trailing: Text(
                    '${japa.progress[c.id]!.total}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: TnColors.navy,
                    ),
                  ),
                  onTap: () => context.push('/chant/c/${c.id}'),
                ),
              ),
        ],
      ),
    );
  }
}

class _Big extends StatelessWidget {
  const _Big({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
        ),
        Text(label, style: const TextStyle(color: TnColors.accentSoft, fontSize: 12)),
      ],
    ),
  );
}
