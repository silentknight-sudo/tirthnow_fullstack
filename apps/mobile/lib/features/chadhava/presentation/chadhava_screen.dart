import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_models.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/place_images.dart';
import '../../bookings/presentation/checkout_flow.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../store/data/store_repository.dart';

const _category = 'chadhava';

final _offeringsProvider = FutureProvider.autoDispose<List<ProductResponse>>(
  (ref) => ref.watch(storeRepositoryProvider).products(category: _category),
);

String _art(String? sub) => 'assets/images/chadhava/${sub ?? 'seva_combo'}.jpg';

/// Chadhava: pick a temple and offerings; a seva partner offers them there with
/// the pilgrim's sankalp. Ordered as a Temple Store "pickup" order whose notes
/// carry the temple and sankalp, so no new order type is needed.
class ChadhavaScreen extends ConsumerStatefulWidget {
  const ChadhavaScreen({super.key});

  @override
  ConsumerState<ChadhavaScreen> createState() => _ChadhavaScreenState();
}

class _ChadhavaScreenState extends ConsumerState<ChadhavaScreen> {
  String? _templeId;
  String? _sub;
  final _qty = <String, int>{};
  final _name = TextEditingController();
  final _gotra = TextEditingController();
  final _wish = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _gotra.dispose();
    _wish.dispose();
    super.dispose();
  }

  Future<void> _offer(List<ProductResponse> all, List<TempleSummaryResponse> temples) async {
    final l = context.l10n;
    final temple = temples.where((t) => t.id == _templeId).firstOrNull;
    final picked = all.where((p) => (_qty[p.id] ?? 0) > 0).toList();
    if (temple == null) return showSnack(context, l.chadhavaNeedTemple);
    if (picked.isEmpty) return showSnack(context, l.chadhavaNeedItem);
    if (_name.text.trim().isEmpty) return showSnack(context, l.chadhavaNeedName);
    final notes = [
      'Chadhava at ${temple.name}',
      'Sankalp: ${_name.text.trim()}',
      if (_gotra.text.trim().isNotEmpty) 'Gotra: ${_gotra.text.trim()}',
      if (_wish.text.trim().isNotEmpty) 'Prayer: ${_wish.text.trim()}',
    ].join(' · ');
    setState(() => _busy = true);
    await placeOrder(
      context,
      ref,
      CreateOrderDto(
        type: 'product',
        product: ProductOrderDto(
          mode: 'pickup',
          items: [
            for (final p in picked) ProductLineInputDto(productId: p.id, quantity: _qty[p.id]!),
          ],
          notes: notes.length > 300 ? notes.substring(0, 300) : notes,
        ),
      ),
      description: '${l.chadhavaTitle} · ${temple.name}',
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final offerings = ref.watch(_offeringsProvider);
    final temples = ref.watch(templesProvider).value ?? const <TempleSummaryResponse>[];
    final cats = ref.watch(storeCategoriesProvider).value ?? const <CategoryResponse>[];
    final subs = cats.where((c) => c.key == _category).firstOrNull?.subcategories ?? const [];
    final hi = Localizations.localeOf(context).languageCode == 'hi';
    final all = offerings.value ?? const <ProductResponse>[];
    final shown = _sub == null ? all : all.where((p) => p.subcategory == _sub).toList();
    final count = _qty.values.fold(0, (s, q) => s + q);
    final total = all.fold<num>(0, (s, p) => s + p.displayPricePaise * (_qty[p.id] ?? 0));

    return Scaffold(
      backgroundColor: TnColors.paper,
      bottomNavigationBar: count == 0
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Color(0x1A000000), blurRadius: 12)],
                ),
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.chadhavaItems(count),
                          style: const TextStyle(color: TnColors.muted, fontSize: 12.5),
                        ),
                        Text(
                          formatRupees(total),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
                        ),
                      ],
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: TnColors.saffron,
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                      ),
                      onPressed: _busy ? null : () => _offer(all, temples),
                      icon: const Icon(Icons.volunteer_activism_rounded),
                      label: Text(l.chadhavaOffer),
                    ),
                  ],
                ),
              ),
            ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 210,
            backgroundColor: const Color(0xFF7A2E0E),
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                l.chadhavaTitle,
                style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/chadhava/banner.jpg', fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0xCC3B1405)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 62,
                    child: Text(
                      l.chadhavaSub,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.3),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Row(
                children: [
                  _Step(1, l.chadhavaStep1, Icons.temple_hindu_rounded),
                  _Step(2, l.chadhavaStep2, Icons.local_florist_rounded),
                  _Step(3, l.chadhavaStep3, Icons.edit_note_rounded),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: _Heading(l.chadhavaTemple)),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 118,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: temples.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final t = temples[i];
                  final on = t.id == _templeId;
                  return GestureDetector(
                    onTap: () => setState(() => _templeId = t.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 108,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: on ? TnColors.saffron : const Color(0xFFEDE7DC),
                          width: on ? 2.5 : 1,
                        ),
                        color: Colors.white,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CoverImage(
                                  t.coverUrl,
                                  height: 80,
                                  radius: 0,
                                  fallbackAsset: templeImage(t.slug),
                                ),
                                if (on)
                                  const Align(
                                    alignment: Alignment.topRight,
                                    child: Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(
                                        Icons.check_circle_rounded,
                                        color: TnColors.saffron,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(6, 5, 6, 6),
                            child: Text(
                              t.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(child: _Heading(l.chadhavaOfferings)),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _Chip(l.chadhavaAll, _sub == null, () => setState(() => _sub = null)),
                  for (final s in subs)
                    _Chip(
                      hi ? s.nameHi : s.name,
                      _sub == s.key,
                      () => setState(() => _sub = s.key),
                    ),
                ],
              ),
            ),
          ),
          if (offerings.isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (all.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l.chadhavaEmpty, textAlign: TextAlign.center),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              sliver: SliverList.separated(
                itemCount: shown.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final p = shown[i];
                  return _Offering(
                    p: p,
                    qty: _qty[p.id] ?? 0,
                    addLabel: l.chadhavaAdd,
                    onChange: (q) => setState(() => _qty[p.id] = q.clamp(0, 99)),
                  );
                },
              ),
            ),
          SliverToBoxAdapter(child: _Heading(l.chadhavaSankalp)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.list(
              children: [
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l.chadhavaName,
                    prefixIcon: const Icon(Icons.person_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _gotra,
                  decoration: InputDecoration(
                    labelText: l.chadhavaGotra,
                    prefixIcon: const Icon(Icons.family_restroom_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _wish,
                  maxLength: 120,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: l.chadhavaWish,
                    prefixIcon: const Icon(Icons.favorite_rounded),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.verified_rounded, color: TnColors.saffron, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l.chadhavaNote,
                          style: const TextStyle(fontSize: 12.5, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.n, this.label, this.icon);
  final int n;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Colors.white, Color(0xFFFFE3C7)]),
              ),
              child: Icon(icon, color: TnColors.saffron),
            ),
            Positioned(
              right: -4,
              top: -4,
              child: CircleAvatar(
                radius: 9,
                backgroundColor: TnColors.navy,
                child: Text(
                  '$n',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.15),
        ),
      ],
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
    child: Text(
      text,
      style: const TextStyle(
        fontFamily: 'Cormorant',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: TnColors.ink,
      ),
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.on, this.onTap);
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: on,
      onSelected: (_) => onTap(),
      selectedColor: TnColors.saffron,
      labelStyle: TextStyle(color: on ? Colors.white : TnColors.ink, fontWeight: FontWeight.w600),
      showCheckmark: false,
    ),
  );
}

class _Offering extends StatelessWidget {
  const _Offering({
    required this.p,
    required this.qty,
    required this.addLabel,
    required this.onChange,
  });
  final ProductResponse p;
  final int qty;
  final String addLabel;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    final mrp = p.mrpPaise;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: qty > 0 ? TnColors.saffron : const Color(0xFFEDE7DC)),
        boxShadow: const [BoxShadow(color: Color(0x0D1C3C6B), blurRadius: 8, offset: Offset(0, 3))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(_art(p.subcategory), width: 104, height: 112, fit: BoxFit.cover),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                  if (p.description != null)
                    Text(
                      p.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: TnColors.muted, height: 1.3),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        formatRupees(p.displayPricePaise),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: TnColors.navy,
                        ),
                      ),
                      if (mrp != null && mrp > p.pricePaise) ...[
                        const SizedBox(width: 6),
                        Text(
                          formatRupees(mrp * p.displayPricePaise / p.pricePaise),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: TnColors.muted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                      const Spacer(),
                      if (qty == 0)
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: TnColors.saffron,
                            side: const BorderSide(color: TnColors.saffron),
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: () => onChange(1),
                          child: Text(addLabel),
                        )
                      else
                        Container(
                          decoration: BoxDecoration(
                            color: TnColors.saffron,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                color: Colors.white,
                                onPressed: () => onChange(qty - 1),
                                icon: const Icon(Icons.remove_rounded, size: 18),
                              ),
                              Text(
                                '$qty',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                color: Colors.white,
                                onPressed: () => onChange(qty + 1),
                                icon: const Icon(Icons.add_rounded, size: 18),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
