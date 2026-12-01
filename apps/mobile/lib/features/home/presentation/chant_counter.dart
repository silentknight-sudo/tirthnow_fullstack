import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_ce/hive.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';

/// Two jaap counters on Home: tap the card to count, the side button resets.
/// Counts stay on the phone (Hive box `tn_chant`); 108 counts make one mala.
class ChantCounters extends StatefulWidget {
  const ChantCounters({super.key});

  @override
  State<ChantCounters> createState() => _ChantCountersState();
}

class _ChantCountersState extends State<ChantCounters> {
  Box<int>? _box;
  final _counts = <String, int>{'radhe': 0, 'ram': 0};

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    try {
      final box = await Hive.openBox<int>('tn_chant');
      if (!mounted) return;
      setState(() {
        _box = box;
        for (final k in _counts.keys) {
          _counts[k] = box.get(k) ?? 0;
        }
      });
    } on Object {
      // Storage unavailable (tests, first launch issues): counts stay in memory.
    }
  }

  void _set(String key, int value) {
    setState(() => _counts[key] = value);
    unawaited(_box?.put(key, value));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _ChantCard(
              label: l.chantRadhe,
              count: _counts['radhe']!,
              color: TnColors.saffron,
              onTap: () => _set('radhe', _counts['radhe']! + 1),
              onReset: () => _set('radhe', 0),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ChantCard(
              label: l.chantRam,
              count: _counts['ram']!,
              color: TnColors.navy,
              onTap: () => _set('ram', _counts['ram']! + 1),
              onReset: () => _set('ram', 0),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChantCard extends StatelessWidget {
  const _ChantCard({
    required this.label,
    required this.count,
    required this.color,
    required this.onTap,
    required this.onReset,
  });

  final String label;
  final int count;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final malas = count ~/ 108;
    return Container(
      height: 76,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        boxShadow: const [
          BoxShadow(color: Color(0x141C3C6B), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(18)),
                onTap: () {
                  unawaited(HapticFeedback.selectionClick());
                  onTap();
                },
                child: Semantics(
                  button: true,
                  label: '$label $count',
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                        Text(
                          '$count',
                          style: const TextStyle(
                            color: TnColors.navy,
                            fontWeight: FontWeight.w800,
                            fontSize: 24,
                            height: 1.1,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          malas > 0 ? l.chantMalas(malas) : l.chantTap,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10.5, color: TnColors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(width: 1, height: 44, color: TnColors.line),
          IconButton(
            tooltip: l.chantReset,
            onPressed: count == 0 ? null : onReset,
            icon: Icon(Icons.restart_alt_rounded, color: count == 0 ? TnColors.line : color),
          ),
        ],
      ),
    );
  }
}
