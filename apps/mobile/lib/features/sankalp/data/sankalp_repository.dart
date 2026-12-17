import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_models.dart';
import '../../../core/providers.dart';

/// Sankalp Seva (ADR-0022): the services are `sankalp` experiences, the
/// categories and mantras come from `/v1/sankalp/*`.
final sankalpServicesProvider = FutureProvider<List<ExperienceResponse>>((ref) async {
  final list = await ref
      .watch(apiClientProvider)
      .getList('/experiences', query: {'group': 'pandit'});
  return list.map(ExperienceResponse.fromJson).where((x) => x.kind == 'sankalp').toList()
    ..sort((a, b) => a.pricePaise.compareTo(b.pricePaise));
});

/// Giriraj Ji Abhishek Seva (experience kind `abhishek`).
final abhishekServicesProvider = FutureProvider<List<ExperienceResponse>>((ref) async {
  final list = await ref
      .watch(apiClientProvider)
      .getList('/experiences', query: {'group': 'pandit'});
  return list.map(ExperienceResponse.fromJson).where((x) => x.kind == 'abhishek').toList();
});

final sankalpCategoriesProvider = FutureProvider<List<SankalpCategoryResponse>>((ref) async {
  final list = await ref.watch(apiClientProvider).getList('/sankalp/categories');
  return list.map(SankalpCategoryResponse.fromJson).toList();
});

/// Active mantras of one vendor (all categories).
final sankalpMantrasProvider = FutureProvider.family<List<SankalpMantraResponse>, String>((
  ref,
  vendorId,
) async {
  final list = await ref
      .watch(apiClientProvider)
      .getList('/sankalp/mantras', query: {'vendorId': vendorId});
  return list.map(SankalpMantraResponse.fromJson).toList();
});

/// Icon and colour per category key; unknown keys fall back to `other`.
(IconData, Color) sankalpIcon(String key) => switch (key) {
  'health' => (Icons.favorite_rounded, const Color(0xFFD9363E)),
  'marriage' => (Icons.diversity_1_rounded, const Color(0xFFD6336C)),
  'santan' => (Icons.child_care_rounded, const Color(0xFFE8590C)),
  'education' => (Icons.menu_book_rounded, const Color(0xFF1971C2)),
  'career' => (Icons.work_rounded, const Color(0xFF5F3DC4)),
  'wealth' => (Icons.currency_rupee_rounded, const Color(0xFFB7791F)),
  'family' => (Icons.family_restroom_rounded, const Color(0xFF2F9E44)),
  'griha_pravesh' => (Icons.home_rounded, const Color(0xFF0C8599)),
  'rin_mukti' => (Icons.lock_open_rounded, const Color(0xFF495057)),
  'pitru_shanti' => (Icons.local_fire_department_rounded, const Color(0xFFC9692A)),
  'manokamna' => (Icons.auto_awesome_rounded, const Color(0xFFE67700)),
  _ => (Icons.more_horiz_rounded, const Color(0xFF6C757D)),
};
