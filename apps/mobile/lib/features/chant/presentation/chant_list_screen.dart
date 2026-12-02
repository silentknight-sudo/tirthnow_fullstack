import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/chants.dart';
import '../data/japa_store.dart';
import 'chant_widgets.dart';

/// All chants: search, category chips and a deity grid. `favourites` opens on the hearts.
class ChantListScreen extends ConsumerStatefulWidget {
  const ChantListScreen({super.key, this.favourites = false});
  final bool favourites;

  @override
  ConsumerState<ChantListScreen> createState() => _ChantListScreenState();
}

enum _Filter { all, popular, favourites, naam, mantra, vedic }

class _ChantListScreenState extends ConsumerState<ChantListScreen> {
  late _Filter _filter = widget.favourites ? _Filter.favourites : _Filter.all;
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final favs = ref.watch(japaProvider).favourites;
    final q = _q.trim().toLowerCase();
    final shown = chants.where((c) {
      final ok = switch (_filter) {
        _Filter.all => true,
        _Filter.popular => c.popular,
        _Filter.favourites => favs.contains(c.id),
        _Filter.naam => c.category == ChantCategory.naam,
        _Filter.mantra => c.category == ChantCategory.mantra,
        _Filter.vedic => c.category == ChantCategory.vedic,
      };
      if (!ok) return false;
      if (q.isEmpty) return true;
      return '${c.text} ${c.roman} ${c.deityEn} ${c.deityHi}'.toLowerCase().contains(q);
    }).toList();
    final labels = {
      _Filter.all: l.chantCatAll,
      _Filter.popular: l.chantPopular,
      _Filter.favourites: l.chantFavourites,
      _Filter.naam: l.chantCatNaam,
      _Filter.mantra: l.chantCatMantra,
      _Filter.vedic: l.chantCatVedic,
    };
    return Scaffold(
      backgroundColor: TnColors.paper,
      appBar: AppBar(title: Text(l.chantAll)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                hintText: l.chantSearch,
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: TnColors.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: TnColors.line),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final f in _Filter.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(labels[f]!),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                      selectedColor: TnColors.navy,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _filter == f ? Colors.white : TnColors.navy,
                        fontWeight: FontWeight.w700,
                      ),
                      showCheckmark: false,
                      side: const BorderSide(color: TnColors.line),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? EmptyState(
                    icon: Icons.favorite_border_rounded,
                    message: _filter == _Filter.favourites ? l.chantNoFavourites : l.chantNoResults,
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: shown.length,
                    itemBuilder: (_, i) {
                      final c = shown[i];
                      return GestureDetector(
                        onTap: () => context.push('/chant/c/${c.id}'),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: TnColors.accentSoft.withValues(alpha: 0.7)),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x1A1C3C6B),
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ChantArt(chant: c, radius: 15),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: const DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [Color(0x000C1A30), Color(0xE60C1A30)],
                                      stops: [0.45, 1],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 8,
                                right: 8,
                                bottom: 8,
                                child: Column(
                                  children: [
                                    Text(
                                      c.deityName(lang),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    Text(
                                      c.text.split('\n').first,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: TnColors.accentSoft,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (favs.contains(c.id))
                                const Positioned(
                                  top: 6,
                                  right: 6,
                                  child: Icon(
                                    Icons.favorite_rounded,
                                    color: TnColors.saffron,
                                    size: 18,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
