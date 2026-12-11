import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_models.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../reviews/presentation/reviews_section.dart';
import '../data/bookings_repository.dart';
import 'checkout_flow.dart';

/// Illustrative dish photos (bundled) used for the "What's on your mind?" row
/// and as restaurant covers until a listing has its own photo.
const _dishes = <(String, String)>[
  ('satvik-thali', 'Thali'),
  ('kachori', 'Kachori'),
  ('peda', 'Peda'),
  ('lassi', 'Lassi'),
  ('masala-chai', 'Chai'),
  ('rabri', 'Rabri'),
  ('poha', 'Poha'),
  ('mini-thali', 'Mini thali'),
];

String _dishAsset(String key) => 'assets/images/food/$key.jpg';

/// A stable cover per restaurant so the list doesn't look repetitive.
String _coverFor(String id) => _dishAsset(_dishes[id.hashCode.abs() % _dishes.length].$1);

/// Zomato-style list: search, dish shortcuts, filter chips, big photo cards.
class RestaurantsScreen extends ConsumerStatefulWidget {
  const RestaurantsScreen({super.key});

  @override
  ConsumerState<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends ConsumerState<RestaurantsScreen> {
  String _q = '';
  String? _dish;
  bool _veg = false;
  bool _satvik = false;
  bool _open = false;
  bool _near = false;

  List<RestaurantResponse> _filter(List<RestaurantResponse> all) {
    final q = _q.trim().toLowerCase();
    final dish = _dish?.toLowerCase();
    final out = all.where((r) {
      if (_veg && !r.isPureVeg) return false;
      if (_satvik && !r.isSatvik) return false;
      if (_open && !r.acceptsOrders) return false;
      if (q.isNotEmpty &&
          !r.name.toLowerCase().contains(q) &&
          !(r.address ?? '').toLowerCase().contains(q) &&
          !(r.menu ?? const []).any((m) => m.name.toLowerCase().contains(q))) {
        return false;
      }
      final menu = r.menu;
      if (dish != null && menu != null && menu.isNotEmpty) {
        return menu.any(
          (m) => m.name.toLowerCase().contains(dish) || m.category.toLowerCase().contains(dish),
        );
      }
      return true;
    }).toList();
    if (_near) out.sort((a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final async = ref.watch(restaurantsProvider);
    return Scaffold(
      backgroundColor: TnColors.paper,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: TnColors.paper,
            surfaceTintColor: Colors.transparent,
            titleSpacing: 0,
            title: Row(
              children: [
                const Icon(Icons.location_on_rounded, color: TnColors.saffron, size: 22),
                const SizedBox(width: 4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.food,
                      style: const TextStyle(
                        fontFamily: 'Cormorant',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: TnColors.navy,
                      ),
                    ),
                    Text(l.foodWhere, style: const TextStyle(fontSize: 12, color: TnColors.muted)),
                  ],
                ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(62),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: TextField(
                  onChanged: (v) => setState(() => _q = v),
                  decoration: InputDecoration(
                    hintText: l.foodSearch,
                    prefixIcon: const Icon(Icons.search_rounded, color: TnColors.saffron),
                    filled: true,
                    fillColor: TnColors.card,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: TnColors.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: TnColors.line),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _PromoBanner(title: l.foodPromoTitle, sub: l.foodPromoSub),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
              child: Text(
                l.foodOnYourMind,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  letterSpacing: 0.3,
                  color: TnColors.ink,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 104,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final (key, name) in _dishes)
                    _DishCircle(
                      asset: _dishAsset(key),
                      label: name,
                      selected: _dish == name,
                      onTap: () => setState(() => _dish = _dish == name ? null : name),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                children: [
                  _Filter(
                    label: l.veg,
                    icon: Icons.eco_rounded,
                    on: _veg,
                    onTap: () => setState(() => _veg = !_veg),
                  ),
                  _Filter(
                    label: l.satvik,
                    icon: Icons.spa_rounded,
                    on: _satvik,
                    onTap: () => setState(() => _satvik = !_satvik),
                  ),
                  _Filter(
                    label: l.foodNearest,
                    icon: Icons.near_me_rounded,
                    on: _near,
                    onTap: () => setState(() => _near = !_near),
                  ),
                  _Filter(
                    label: l.foodOpenNow,
                    icon: Icons.storefront_rounded,
                    on: _open,
                    onTap: () => setState(() => _open = !_open),
                  ),
                ],
              ),
            ),
          ),
          ...async.when(
            loading: () => [
              const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
            ],
            error: (e, _) => [
              SliverFillRemaining(
                child: Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(restaurantsProvider),
                    child: Text(errorText(context, e)),
                  ),
                ),
              ),
            ],
            data: (all) {
              final list = _filter(all);
              return [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                    child: Text(
                      l.foodCount(list.length).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: TnColors.muted,
                      ),
                    ),
                  ),
                ),
                if (list.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: EmptyState(icon: Icons.restaurant_outlined),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    sliver: SliverList.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 16),
                      itemBuilder: (_, i) => _RestaurantCard(r: list[i]),
                    ),
                  ),
              ];
            },
          ),
        ],
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.title, required this.sub});

  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) => Container(
    height: 148,
    margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(colors: [TnColors.navy, Color(0xFF2A5490)]),
      boxShadow: const [BoxShadow(color: Color(0x331C3C6B), blurRadius: 16, offset: Offset(0, 6))],
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        Positioned(
          right: -24,
          top: -10,
          bottom: -10,
          child: Container(
            width: 170,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: TnColors.accentSoft, width: 3),
              image: DecorationImage(
                image: AssetImage(_dishAsset('satvik-thali')),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 150, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: TnColors.saffron,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'SATVIK',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 2,
                style: const TextStyle(
                  fontFamily: 'Cormorant',
                  color: TnColors.paper,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xCCF7F6F1), fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DishCircle extends StatelessWidget {
  const _DishCircle({
    required this.asset,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String asset;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? TnColors.saffron : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: CircleAvatar(radius: 32, backgroundImage: AssetImage(asset)),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? TnColors.accent : TnColors.ink,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Filter extends StatelessWidget {
  const _Filter({required this.label, required this.icon, required this.on, required this.onTap});

  final String label;
  final IconData icon;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: on ? TnColors.saffron.withValues(alpha: 0.12) : TnColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: on ? TnColors.saffron : TnColors.line),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: on ? TnColors.accent : TnColors.muted),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: on ? TnColors.accent : TnColors.ink,
              ),
            ),
            if (on) ...[
              const SizedBox(width: 4),
              const Icon(Icons.close_rounded, size: 14, color: TnColors.accent),
            ],
          ],
        ),
      ),
    ),
  );
}

class _RestaurantCard extends StatelessWidget {
  const _RestaurantCard({required this.r});

  final RestaurantResponse r;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final menu = r.menu ?? const <MenuItemResponse>[];
    final cheapest = menu.isEmpty
        ? null
        : menu.map((m) => m.displayPricePaise).reduce((a, b) => a < b ? a : b);
    final cuisines = {for (final m in menu) m.category}.take(3).join(' · ');
    return InkWell(
      onTap: () => context.push('/book/restaurants/${r.id}'),
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        decoration: BoxDecoration(
          color: TnColors.card,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(color: Color(0x1A1C3C6B), blurRadius: 18, offset: Offset(0, 6)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
              child: SizedBox(
                height: 176,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(_coverFor(r.id), fit: BoxFit.cover),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0x00000000), Color(0xB3000000)],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(0xE6FFFFFF),
                        child: Icon(
                          Icons.favorite_border_rounded,
                          size: 18,
                          color: TnColors.sos.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                    if (r.isPureVeg)
                      Positioned(
                        top: 12,
                        left: 12,
                        child: _Badge(
                          text: l.veg,
                          color: TnColors.success,
                          icon: Icons.eco_rounded,
                        ),
                      ),
                    Positioned(
                      left: 14,
                      bottom: 12,
                      right: 14,
                      child: Row(
                        children: [
                          if (cheapest != null)
                            Text(
                              l.foodFrom(formatRupees(cheapest, locale: context.lang)),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          const Spacer(),
                          if (r.distanceKm != null)
                            _Badge(
                              text: '${r.distanceKm!.toStringAsFixed(1)} km',
                              color: TnColors.navy,
                              icon: Icons.near_me_rounded,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          r.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: TnColors.ink,
                          ),
                        ),
                      ),
                      if (r.isSatvik)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: TnColors.saffron,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.spa_rounded, size: 12, color: Colors.white),
                              const SizedBox(width: 3),
                              Text(
                                l.satvik,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  if (cuisines.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        cuisines,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: TnColors.muted, fontSize: 13),
                      ),
                    ),
                  if (r.address != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        r.address!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: TnColors.muted, fontSize: 13),
                      ),
                    ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(height: 1, color: TnColors.line),
                  ),
                  Row(
                    children: [
                      Icon(
                        r.acceptsOrders
                            ? Icons.shopping_bag_rounded
                            : Icons.do_not_disturb_on_rounded,
                        size: 16,
                        color: r.acceptsOrders ? TnColors.success : TnColors.muted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        r.acceptsOrders ? l.foodPickupReady : l.foodClosed,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: r.acceptsOrders ? TnColors.success : TnColors.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color, required this.icon});

  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.white),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}

/// Restaurant page: photo header, info card, category chips, dish rows with
/// photo + ADD on the right, and a floating cart bar.
class RestaurantDetailScreen extends ConsumerStatefulWidget {
  const RestaurantDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends ConsumerState<RestaurantDetailScreen> {
  final Map<String, int> _cart = {};
  bool _jain = false;
  String? _category;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final restaurant = ref.watch(restaurantProvider(widget.id));
    return AsyncView(
      value: restaurant,
      onRetry: () => ref.invalidate(restaurantProvider(widget.id)),
      builder: (r) {
        final all = (r.menu ?? const <MenuItemResponse>[]).where((m) => m.isAvailable).toList();
        final total = all.fold<num>(0, (sum, m) => sum + m.displayPricePaise * (_cart[m.id] ?? 0));
        final count = _cart.values.fold<int>(0, (a, b) => a + b);
        final cats = <String>{for (final m in all) m.category}.toList();
        final menu = all
            .where((m) => (!_jain || m.isJain) && (_category == null || m.category == _category))
            .toList();
        final byCategory = <String, List<MenuItemResponse>>{};
        for (final m in menu) {
          byCategory.putIfAbsent(m.category, () => []).add(m);
        }
        return Scaffold(
          backgroundColor: TnColors.paper,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 230,
                backgroundColor: TnColors.navy,
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    r.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'Cormorant',
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(_coverFor(r.id), fit: BoxFit.cover),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x66000000), Color(0x00000000), Color(0xCC0C1A30)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: TnColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: TnColors.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (r.isPureVeg)
                            _Badge(text: l.veg, color: TnColors.success, icon: Icons.eco_rounded),
                          if (r.isSatvik)
                            _Badge(
                              text: l.satvik,
                              color: TnColors.saffron,
                              icon: Icons.spa_rounded,
                            ),
                          _Badge(
                            text: r.acceptsOrders ? l.foodPickupReady : l.foodClosed,
                            color: r.acceptsOrders ? TnColors.navy : TnColors.muted,
                            icon: Icons.shopping_bag_rounded,
                          ),
                        ],
                      ),
                      if (r.address != null) ...[
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.place_outlined, size: 16, color: TnColors.muted),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                r.address!,
                                style: const TextStyle(color: TnColors.muted, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 50,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                    children: [
                      _Filter(
                        label: l.foodJain,
                        icon: Icons.eco_outlined,
                        on: _jain,
                        onTap: () => setState(() => _jain = !_jain),
                      ),
                      for (final c in cats)
                        _Filter(
                          label: c,
                          icon: Icons.restaurant_menu_rounded,
                          on: _category == c,
                          onTap: () => setState(() => _category = _category == c ? null : c),
                        ),
                    ],
                  ),
                ),
              ),
              for (final entry in byCategory.entries) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(
                      '${entry.key}  (${entry.value.length})',
                      style: const TextStyle(
                        fontFamily: 'Cormorant',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: TnColors.navy,
                      ),
                    ),
                  ),
                ),
                SliverList.separated(
                  itemCount: entry.value.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, indent: 16, endIndent: 16, color: TnColors.line),
                  itemBuilder: (_, i) {
                    final m = entry.value[i];
                    return _DishRow(
                      m: m,
                      qty: _cart[m.id] ?? 0,
                      onChanged: r.acceptsOrders
                          ? (v) => setState(() => v == 0 ? _cart.remove(m.id) : _cart[m.id] = v)
                          : null,
                    );
                  },
                ),
              ],
              SliverToBoxAdapter(
                child: ReviewsSection(targetType: 'restaurant', targetId: r.id),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 110)),
            ],
          ),
          bottomNavigationBar: _cart.isEmpty
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Material(
                      color: TnColors.success,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => placeOrder(
                          context,
                          ref,
                          CreateOrderDto(
                            type: 'food',
                            food: FoodOrderDto(
                              restaurantId: r.id,
                              mode: 'pickup',
                              items: [
                                for (final e in _cart.entries)
                                  FoodLineDto(menuItemId: e.key, quantity: e.value),
                              ],
                            ),
                          ),
                          description: r.name,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                          child: Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    l.foodItems(count),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    formatRupees(total, locale: context.lang),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Text(
                                l.foodCheckout,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              const Icon(Icons.arrow_right_rounded, color: Colors.white, size: 30),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({required this.m, required this.qty, required this.onChanged});

  final MenuItemResponse m;
  final int qty;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    border: Border.all(color: TnColors.success, width: 1.5),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: const Center(
                    child: CircleAvatar(radius: 3.5, backgroundColor: TnColors.success),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  m.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: TnColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupees(m.displayPricePaise, locale: context.lang),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: TnColors.ink),
                ),
                if (m.isJain)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      l.foodJain,
                      style: const TextStyle(
                        color: TnColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 124,
            height: 128,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 124,
                    height: 112,
                    child: CoverImage(
                      m.imageUrl,
                      height: 112,
                      radius: 16,
                      fallbackAsset: _coverFor(m.id),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 0,
                  child: _Add(qty: qty, onChanged: onChanged),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Add extends StatelessWidget {
  const _Add({required this.qty, required this.onChanged});

  final int qty;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final box = BoxDecoration(
      color: qty == 0 ? TnColors.card : TnColors.success,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: TnColors.success),
      boxShadow: const [BoxShadow(color: Color(0x261C3C6B), blurRadius: 8, offset: Offset(0, 3))],
    );
    if (qty == 0) {
      return InkWell(
        onTap: change == null ? null : () => change(1),
        child: Container(
          height: 36,
          decoration: box,
          alignment: Alignment.center,
          child: Text(
            context.l10n.addToOrder.toUpperCase(),
            style: TextStyle(
              color: change == null ? TnColors.muted : TnColors.success,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ),
      );
    }
    return Container(
      height: 36,
      decoration: box,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: change == null ? null : () => change(qty - 1),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.remove_rounded, color: Colors.white, size: 18),
            ),
          ),
          Text(
            '$qty',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
          ),
          InkWell(
            onTap: change == null || qty >= 20 ? null : () => change(qty + 1),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.add_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
