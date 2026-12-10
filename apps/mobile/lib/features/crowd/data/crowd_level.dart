import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_models.dart';
import '../../../core/widgets/common.dart';
import '../../catalog/data/catalog_repository.dart';

/// The app shows crowd in exactly three bands everywhere: high, moderate, low.
const crowdHighColor = Color(0xFFD9363E);
const crowdModerateColor = Color(0xFFE8890C);
const crowdLowColor = Color(0xFF2F9E44);

/// Band from a temple's usual crowd level (0–4), used when no live reading exists.
String crowdBandOf(num level) => level >= 3 ? 'high' : (level >= 2 ? 'moderate' : 'low');

String crowdBandName(BuildContext context, String band) {
  final l = context.l10n;
  return switch (band) {
    'high' => l.crowdHigh,
    'moderate' => l.crowdModerate,
    _ => l.crowdLow,
  };
}

Color crowdBandColor(String band) => switch (band) {
  'high' => crowdHighColor,
  'moderate' => crowdModerateColor,
  _ => crowdLowColor,
};

/// Current band for a temple: the live crowd feed when loaded, else its usual level.
String liveCrowdBand(WidgetRef ref, String templeId, num level) {
  final feed = ref.watch(crowdProvider).value;
  for (final t in feed?.temples ?? const <TempleCrowdResponse>[]) {
    if (t.templeId == templeId) return t.level;
  }
  return crowdBandOf(level);
}
