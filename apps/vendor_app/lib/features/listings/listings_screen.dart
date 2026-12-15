import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/api_models.dart';
import '../../core/format/formatters.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../pandit/pandit_listings.dart';
import '../shared/partner_ui.dart';
import '../shared/signature.dart';
import '../vendor/data/vendor_repository.dart';

final _productsProvider = FutureProvider.family<List<ProductResponse>, String>(
  (ref, id) => ref.watch(vendorRepositoryProvider).products(id),
);
final _vehiclesProvider = FutureProvider.family<List<VehicleResponse>, String>(
  (ref, id) => ref.watch(vendorRepositoryProvider).vehicles(id),
);
final _faresProvider = FutureProvider.family<List<CabFareResponse>, String>(
  (ref, id) => ref.watch(vendorRepositoryProvider).fares(id),
);
final _hotelsProvider = FutureProvider.family<List<HotelResponse>, String>(
  (ref, id) => ref.watch(vendorRepositoryProvider).hotels(id),
);
final _restaurantsProvider = FutureProvider.family<List<RestaurantResponse>, String>(
  (ref, id) => ref.watch(vendorRepositoryProvider).restaurants(id),
);

/// What a partner sells, by service type.
class ListingsScreen extends StatelessWidget {
  const ListingsScreen({required this.vendor, super.key});

  final VendorResponse vendor;

  @override
  Widget build(BuildContext context) => switch (vendor.type) {
    'cab' => _CabListings(vendor: vendor),
    'hotel' || 'dharamshala' => _StayListings(vendor: vendor),
    'restaurant' => _FoodListings(vendor: vendor),
    'pandit' || 'experience' => PanditListings(vendor: vendor),
    _ => _StoreListings(vendor: vendor),
  };
}

Future<void> _guard(BuildContext context, Future<void> Function() fn) async {
  try {
    await fn();
    if (context.mounted) {
      Navigator.of(context).pop();
      showSnack(context, context.l10n.saved);
    }
  } on Object catch (e) {
    if (context.mounted) showSnack(context, errorText(context, e));
  }
}

// ───────────────────────── Temple Store ─────────────────────────

class _StoreListings extends ConsumerStatefulWidget {
  const _StoreListings({required this.vendor});

  final VendorResponse vendor;

  @override
  ConsumerState<_StoreListings> createState() => _StoreListingsState();
}

class _StoreListingsState extends ConsumerState<_StoreListings> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final vid = widget.vendor.id;
    final list = ref.watch(_productsProvider(vid));
    ref.watch(storeCatalogueProvider); // preload for the product form
    final items = list.value ?? const <ProductResponse>[];
    final active = items.where((p) => p.isPublished).length;
    final lowStock = items.where((p) => p.stock <= 3).length;
    return Scaffold(
      floatingActionButton: items.isEmpty
          ? null
          : _AddFab(label: l.addProduct, onTap: () => _productForm(context, ref, vid, null)),
      body: Column(
        children: [
          DuskHeader(
            title: l.storeTitle,
            subtitle: l.listingsSub,
            bottom: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _HeadStat(Icons.inventory_2_rounded, '${items.length}', l.storeProducts),
                    const SizedBox(width: 8),
                    _HeadStat(Icons.visibility_rounded, '$active', l.storeLive),
                    const SizedBox(width: 8),
                    _HeadStat(Icons.warning_amber_rounded, '$lowStock', l.storeLow),
                  ],
                ),
                const SizedBox(height: 12),
                _Segments(
                  value: _filter,
                  onChanged: (v) => setState(() => _filter = v),
                  options: [
                    ('all', '${l.all} (${items.length})'),
                    ('active', '${l.active} ($active)'),
                    ('draft', '${l.draft} (${items.length - active})'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView(
              value: list,
              onRetry: () => ref.invalidate(_productsProvider(vid)),
              builder: (all) {
                final shown = all
                    .where((p) => _filter == 'all' || (_filter == 'active') == p.isPublished)
                    .toList();
                if (shown.isEmpty) {
                  return EmptyState(
                    icon: Icons.storefront_outlined,
                    message: all.isEmpty ? l.emptyStore : l.emptyList,
                    hint: all.isEmpty ? l.emptyStoreHint : null,
                    actionLabel: l.addProduct,
                    onAction: () => _productForm(context, ref, vid, null),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 170),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.66,
                  ),
                  itemCount: shown.length,
                  itemBuilder: (_, i) => _ProductCard(
                    p: shown[i],
                    onTap: () => _productForm(context, ref, vid, shown[i]),
                    onToggle: (on) async {
                      try {
                        await ref.read(vendorRepositoryProvider).saveProduct(vid, {
                          'isPublished': on,
                        }, productId: shown[i].id);
                        ref.invalidate(_productsProvider(vid));
                      } on Object catch (e) {
                        if (context.mounted) showSnack(context, errorText(context, e));
                      }
                    },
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

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.p, required this.onTap, required this.onToggle});

  final ProductResponse p;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final out = p.stock == 0;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: TnColors.line),
            boxShadow: const [
              BoxShadow(color: Color(0x141C3C6B), blurRadius: 14, offset: Offset(0, 6)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (p.imageUrls.isNotEmpty)
                      Image.network(
                        p.imageUrls.first,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const _NoImage(),
                      )
                    else
                      const _NoImage(),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: _Tag(
                        p.isPublished ? l.storeLive : l.draft,
                        p.isPublished ? const Color(0xFF2E9E5B) : TnColors.muted,
                      ),
                    ),
                    if (out || p.stock <= 3)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: _Tag(out ? l.outOfStock : l.inStock('${p.stock}'), TnColors.sos),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 6, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: PColors.night,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatRupees(p.displayPricePaise),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: TnColors.saffron,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${l.sold('${p.soldCount}')} · ${l.inStock('${p.stock}')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: TnColors.muted),
                          ),
                        ),
                        Transform.scale(
                          scale: 0.75,
                          child: Switch(value: p.isPublished, onChanged: onToggle),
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

class _Tag extends StatelessWidget {
  const _Tag(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
    child: Text(
      text,
      style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
    ),
  );
}

/// Small number + label on the night header.
class _HeadStat extends StatelessWidget {
  const _HeadStat(this.icon, this.value, this.label);

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: PColors.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 10.5),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Pill segmented control for the night header.
class _Segments extends StatelessWidget {
  const _Segments({required this.value, required this.onChanged, required this.options});

  final String value;
  final ValueChanged<String> onChanged;
  final List<(String, String)> options;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        for (final (key, label) in options)
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  gradient: value == key ? PColors.goldGradient : null,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: value == key ? PColors.night : Colors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Add button that sits above the floating bottom bar.
class _AddFab extends StatelessWidget {
  const _AddFab({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 90),
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [TnColors.accentSoft, TnColors.saffron]),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: TnColors.saffron.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add_rounded, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _NoImage extends StatelessWidget {
  const _NoImage();

  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFFFFF1E4),
    child: const Icon(Icons.image_outlined, color: TnColors.accentSoft, size: 36),
  );
}

Future<void> _productForm(BuildContext context, WidgetRef ref, String vid, ProductResponse? p) {
  final l = context.l10n;
  final form = GlobalKey<FormState>();
  final name = TextEditingController(text: p?.name);
  final desc = TextEditingController(text: p?.description);
  final price = TextEditingController(text: p == null ? '' : rupeesText(p.pricePaise));
  final mrp = TextEditingController(text: p?.mrpPaise == null ? '' : rupeesText(p!.mrpPaise!));
  final stock = TextEditingController(text: p == null ? '' : '${p.stock}');
  final unit = TextEditingController(text: p?.unit ?? 'piece');
  final catalogue = ref.read(storeCatalogueProvider).value ?? const <CategoryResponse>[];
  var category = p?.category ?? (catalogue.isEmpty ? 'other' : catalogue.first.key);
  String? subcategory = p?.subcategory;
  var published = p?.isPublished ?? true;
  var wildlife = p?.category == 'morpankh_braj';
  String? mediaId;
  var uploading = false;
  return showFormSheet<void>(
    context,
    p == null ? l.addProduct : l.edit,
    StatefulBuilder(
      builder: (context, setState) => Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              onPressed: uploading
                  ? null
                  : () async {
                      final x = await ImagePicker().pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 1600,
                        imageQuality: 85,
                      );
                      if (x == null) return;
                      setState(() => uploading = true);
                      try {
                        mediaId = await ref
                            .read(vendorRepositoryProvider)
                            .upload(
                              'listing_image',
                              await x.readAsBytes(),
                              x.mimeType ?? 'image/jpeg',
                            );
                      } on Object catch (e) {
                        if (context.mounted) showSnack(context, errorText(context, e));
                      } finally {
                        setState(() => uploading = false);
                      }
                    },
              icon: Icon(mediaId == null ? Icons.add_a_photo_outlined : Icons.check_circle_rounded),
              label: Text(uploading ? '…' : l.addPhoto),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: name,
              decoration: InputDecoration(labelText: l.productName),
              validator: (v) => requiredText(l, v),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: catalogue.any((c) => c.key == category) ? category : null,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.category),
              items: [
                for (final c in catalogue)
                  DropdownMenuItem(
                    value: c.key,
                    child: Text(catalogueName(context, c.nameHi, c.name)),
                  ),
              ],
              validator: (v) => v == null ? l.required : null,
              onChanged: (v) => setState(() {
                category = v ?? category;
                subcategory = null;
              }),
            ),
            ...() {
              final subs =
                  catalogue.where((c) => c.key == category).firstOrNull?.subcategories ??
                  const <SubcategoryResponse>[];
              if (subs.isEmpty) return const <Widget>[];
              final chosen = subs.where((s) => s.key == subcategory).firstOrNull;
              return [
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  key: ValueKey('sub-$category'),
                  initialValue: chosen?.key,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.subCategory),
                  items: [
                    for (final s in subs)
                      DropdownMenuItem(
                        value: s.key,
                        child: Text(catalogueName(context, s.nameHi, s.name)),
                      ),
                  ],
                  onChanged: (v) => setState(() => subcategory = v),
                ),
                if (chosen != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${l.examples}: ${chosen.examples.join(', ')}',
                      style: const TextStyle(fontSize: 12, color: TnColors.muted),
                    ),
                  ),
              ];
            }(),
            const SizedBox(height: 10),
            TextFormField(
              controller: desc,
              maxLines: 2,
              decoration: InputDecoration(labelText: l.description),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: price,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: l.basePrice),
                    validator: (v) => rupeesField(l, v),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: mrp,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: l.mrp),
                    validator: (v) => rupeesField(l, v, optional: true),
                  ),
                ),
              ],
            ),
            PricePreview(controller: price),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: stock,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l.stock),
                    validator: (v) => intField(l, v),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: unit,
                    decoration: InputDecoration(labelText: l.unit),
                  ),
                ),
              ],
            ),
            if (category == 'prasad_bhog' || category == 'panchagavya')
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l.fssaiNeeded,
                  style: const TextStyle(fontSize: 12, color: TnColors.saffron),
                ),
              ),
            if (category == 'morpankh_braj')
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: wildlife,
                onChanged: (v) => setState(() => wildlife = v ?? false),
                title: Text(l.wildlifeDeclaration, style: const TextStyle(fontSize: 13)),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: published,
              title: Text(l.published),
              onChanged: (v) => setState(() => published = v),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                if (!form.currentState!.validate()) return;
                if (category == 'morpankh_braj' && !wildlife) {
                  showSnack(context, l.wildlifeDeclaration);
                  return;
                }
                final body = <String, dynamic>{
                  'wildlifeDeclaration': ?(category == 'morpankh_braj' ? true : null),
                  'name': name.text.trim(),
                  'description': desc.text.trim().isEmpty ? null : desc.text.trim(),
                  'category': category,
                  'subcategory': subcategory,
                  'unit': unit.text.trim().toLowerCase(),
                  'pricePaise': toPaise(price.text),
                  'mrpPaise': toPaise(mrp.text),
                  'stock': int.parse(stock.text.trim()),
                  'isPublished': published,
                  'mediaIds': ?(mediaId == null ? null : [mediaId]),
                }..removeWhere((_, v) => v == null);
                _guard(context, () async {
                  await ref.read(vendorRepositoryProvider).saveProduct(vid, body, productId: p?.id);
                  ref.invalidate(_productsProvider(vid));
                });
              },
              child: Text(l.save),
            ),
            if (p != null)
              TextButton(
                onPressed: () => _guard(context, () async {
                  await ref.read(vendorRepositoryProvider).deleteProduct(vid, p.id);
                  ref.invalidate(_productsProvider(vid));
                }),
                style: TextButton.styleFrom(foregroundColor: TnColors.sos),
                child: Text(l.delete),
              ),
          ],
        ),
      ),
    ),
  );
}

// ───────────────────────── Cabs ─────────────────────────

class _CabListings extends ConsumerStatefulWidget {
  const _CabListings({required this.vendor});

  final VendorResponse vendor;

  @override
  ConsumerState<_CabListings> createState() => _CabListingsState();
}

class _CabListingsState extends ConsumerState<_CabListings> {
  String _tab = 'vehicles';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final vendor = widget.vendor;
    final vehicles = ref.watch(_vehiclesProvider(vendor.id));
    final fares = ref.watch(_faresProvider(vendor.id));
    final list = vehicles.value ?? const <VehicleResponse>[];
    final online = list.where((v) => v.isActive).length;
    final priced = fares.value?.length ?? 0;
    return Scaffold(
      floatingActionButton: _tab == 'vehicles' && list.isNotEmpty
          ? _AddFab(label: l.addVehicle, onTap: () => _vehicleForm(context, ref, vendor.id))
          : null,
      body: Column(
        children: [
          DuskHeader(
            title: l.cabTitle,
            subtitle: l.listingsSub,
            bottom: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _HeadStat(Icons.local_taxi_rounded, '${list.length}', l.vehicles),
                    const SizedBox(width: 8),
                    _HeadStat(Icons.wifi_tethering_rounded, '$online', l.cabOnline),
                    const SizedBox(width: 8),
                    _HeadStat(
                      Icons.currency_rupee_rounded,
                      '$priced/${cabClasses.length}',
                      l.fares,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _Segments(
                  value: _tab,
                  onChanged: (v) => setState(() => _tab = v),
                  options: [('vehicles', l.vehicles), ('fares', l.fares)],
                ),
              ],
            ),
          ),
          Expanded(
            child: _tab == 'vehicles'
                ? AsyncView(
                    value: vehicles,
                    onRetry: () => ref.invalidate(_vehiclesProvider(vendor.id)),
                    builder: (list) => list.isEmpty
                        ? EmptyState(
                            icon: Icons.local_taxi_outlined,
                            message: l.emptyCab,
                            hint: l.emptyCabHint,
                            actionLabel: l.addVehicle,
                            onAction: () => _vehicleForm(context, ref, vendor.id),
                          )
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 170),
                            children: [
                              for (final v in list)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _VehicleCard(
                                    v: v,
                                    onToggle: (on) async {
                                      try {
                                        await ref.read(vendorRepositoryProvider).saveVehicle(
                                          vendor.id,
                                          {'isActive': on},
                                          vehicleId: v.id,
                                        );
                                        ref.invalidate(_vehiclesProvider(vendor.id));
                                      } on Object catch (e) {
                                        if (context.mounted) {
                                          showSnack(context, errorText(context, e));
                                        }
                                      }
                                    },
                                  ),
                                ),
                            ],
                          ),
                  )
                : AsyncView(
                    value: fares,
                    onRetry: () => ref.invalidate(_faresProvider(vendor.id)),
                    builder: (fares) => ListView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF4E6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline_rounded, color: TnColors.saffron),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l.priceNote,
                                  style: const TextStyle(color: TnColors.ink, fontSize: 12.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final cls in cabClasses)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _FareTile(
                              cls: cls,
                              fare: fares.where((f) => f.class_ == cls).firstOrNull,
                              onTap: () => _fareForm(
                                context,
                                ref,
                                vendor.id,
                                cls,
                                fares.where((f) => f.class_ == cls).firstOrNull,
                              ),
                            ),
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

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.v, required this.onToggle});

  final VehicleResponse v;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TnColors.line),
        boxShadow: const [
          BoxShadow(color: Color(0x141C3C6B), blurRadius: 14, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 8, 10),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: PColors.goldGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(cabIcon(v.class_), color: PColors.night, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD84D),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: PColors.night, width: 1.2),
                        ),
                        child: Text(
                          v.registrationNo.toUpperCase(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                            fontSize: 13,
                            color: PColors.night,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        [
                          cabLabel(l, v.class_),
                          if ((v.model ?? '').isNotEmpty) v.model!,
                        ].join(' · '),
                        style: const TextStyle(fontWeight: FontWeight.w700, color: PColors.night),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Switch(value: v.isActive, onChanged: onToggle),
                    Text(
                      v.isActive ? l.cabOnline : l.cabOffline,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: v.isActive ? const Color(0xFF2E9E5B) : TnColors.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFFBF6EC),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Row(
              children: [
                const Icon(Icons.event_seat_rounded, size: 16, color: TnColors.muted),
                const SizedBox(width: 4),
                Text('${l.seats}: ${v.seats}', style: const TextStyle(fontSize: 12.5)),
                const SizedBox(width: 16),
                const Icon(Icons.person_rounded, size: 16, color: TnColors.muted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    v.driverName ?? l.cabNoDriver,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5),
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

class _FareTile extends StatelessWidget {
  const _FareTile({required this.cls, required this.fare, required this.onTap});

  final String cls;
  final CabFareResponse? fare;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = fare;
    return PanelCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(cabIcon(cls), color: TnColors.navy),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cabLabel(l, cls), style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  f == null
                      ? l.setFare
                      : '${formatRupees(f.baseFarePaise)} + ${formatRupees(f.perKmPaise)}/km · min ${formatRupees(f.minFarePaise)}',
                  style: const TextStyle(color: TnColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(f == null ? Icons.add_circle_outline : Icons.edit_outlined, color: TnColors.accent),
        ],
      ),
    );
  }
}

Future<void> _vehicleForm(BuildContext context, WidgetRef ref, String vid) {
  final l = context.l10n;
  final form = GlobalKey<FormState>();
  final reg = TextEditingController();
  final model = TextEditingController();
  final seats = TextEditingController(text: '4');
  final driver = TextEditingController();
  var cls = 'sedan';
  return showFormSheet<void>(
    context,
    l.addVehicle,
    StatefulBuilder(
      builder: (context, setState) => Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in cabClasses)
                  ChoiceChip(
                    avatar: Icon(cabIcon(c), size: 18),
                    label: Text(cabLabel(l, c)),
                    selected: cls == c,
                    onSelected: (_) => setState(() {
                      cls = c;
                      seats.text = switch (c) {
                        'bike' => '1',
                        'auto' || 'e_rickshaw' => '3',
                        'suv' => '6',
                        'tempo_traveller' => '12',
                        _ => '4',
                      };
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: reg,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: l.regNo, hintText: 'UP85AB1234'),
              validator: (v) => requiredText(l, v),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: model,
              decoration: InputDecoration(labelText: l.model),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: seats,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.seats),
              validator: (v) => intField(l, v, min: 1, max: 20),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: driver,
              decoration: InputDecoration(labelText: l.driverName),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (!form.currentState!.validate()) return;
                _guard(context, () async {
                  await ref.read(vendorRepositoryProvider).saveVehicle(vid, {
                    'class': cls,
                    'registrationNo': reg.text.trim().toUpperCase().replaceAll(' ', ''),
                    'model': ?(model.text.trim().isEmpty ? null : model.text.trim()),
                    'seats': int.parse(seats.text.trim()),
                    'driverName': ?(driver.text.trim().isEmpty ? null : driver.text.trim()),
                  });
                  ref.invalidate(_vehiclesProvider(vid));
                });
              },
              child: Text(l.save),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _fareForm(
  BuildContext context,
  WidgetRef ref,
  String vid,
  String cls,
  CabFareResponse? f,
) {
  final l = context.l10n;
  final form = GlobalKey<FormState>();
  final base = TextEditingController(text: f == null ? '' : rupeesText(f.baseFarePaise));
  final km = TextEditingController(text: f == null ? '' : rupeesText(f.perKmPaise));
  final min = TextEditingController(text: f == null ? '0' : rupeesText(f.perMinPaise));
  final minFare = TextEditingController(text: f == null ? '' : rupeesText(f.minFarePaise));
  final night = TextEditingController(text: '${f?.nightSurchargePct ?? 0}');
  Widget field(TextEditingController c, String label, {bool pct = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      validator: (v) =>
          pct ? intField(l, v, max: 100) : (toPaise(v ?? '') == null ? l.invalidValue : null),
    ),
  );
  return showFormSheet<void>(
    context,
    '${l.setFare} · ${cabLabel(l, cls)}',
    Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field(base, l.baseFare),
          field(km, l.perKm),
          field(min, l.perMin),
          field(minFare, l.minFare),
          field(night, l.nightPct, pct: true),
          PricePreview(controller: minFare),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              _guard(context, () async {
                await ref
                    .read(vendorRepositoryProvider)
                    .saveFare(
                      vid,
                      cls,
                      UpsertCabFareDto(
                        baseFarePaise: toPaise(base.text)!,
                        perKmPaise: toPaise(km.text)!,
                        perMinPaise: toPaise(min.text)!,
                        minFarePaise: toPaise(minFare.text)!,
                        nightSurchargePct: int.parse(night.text.trim()),
                      ),
                    );
                ref.invalidate(_faresProvider(vid));
              });
            },
            child: Text(l.save),
          ),
        ],
      ),
    ),
  );
}

// ───────────────────────── Hotels & dharamshalas ─────────────────────────

class _StayListings extends ConsumerWidget {
  const _StayListings({required this.vendor});

  final VendorResponse vendor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final hotels = ref.watch(_hotelsProvider(vendor.id));
    return Scaffold(
      floatingActionButton: (hotels.value?.isEmpty ?? true)
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 90),
              child: FloatingActionButton.extended(
                onPressed: () => _propertyForm(context, ref, vendor),
                icon: const Icon(Icons.add),
                label: Text(l.addProperty),
              ),
            ),
      body: Column(
        children: [
          DuskHeader(title: l.properties, subtitle: l.listingsSub),
          Expanded(
            child: AsyncView(
              value: hotels,
              onRetry: () => ref.invalidate(_hotelsProvider(vendor.id)),
              builder: (list) => list.isEmpty
                  ? EmptyState(
                      icon: Icons.hotel_outlined,
                      message: l.emptyStays,
                      hint: l.emptyStaysHint,
                      actionLabel: l.addProperty,
                      onAction: () => _propertyForm(context, ref, vendor),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                      children: [
                        for (final h in list)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: PanelCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SizedBox(
                                    height: 120,
                                    child: h.coverUrl != null
                                        ? Image.network(
                                            h.coverUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) => Image.asset(
                                              serviceFor(vendor.type).image,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : Image.asset(
                                            serviceFor(vendor.type).image,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                h.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ),
                                            Pill(
                                              h.isPublished ? l.published : l.hidden,
                                              color: h.isPublished
                                                  ? TnColors.success
                                                  : TnColors.muted,
                                            ),
                                          ],
                                        ),
                                        Text(
                                          h.address,
                                          style: const TextStyle(
                                            color: TnColors.muted,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          l.roomTypes,
                                          style: const TextStyle(fontWeight: FontWeight.w600),
                                        ),
                                        for (final r in h.roomTypes ?? const <RoomTypeResponse>[])
                                          ListTile(
                                            dense: true,
                                            contentPadding: EdgeInsets.zero,
                                            leading: const Icon(
                                              Icons.bed_rounded,
                                              color: TnColors.accent,
                                            ),
                                            title: Text(r.name),
                                            subtitle: Text(
                                              '${l.maxGuests}: ${r.maxGuests} · ${l.totalRooms}: ${r.totalRooms}',
                                            ),
                                            trailing: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  formatRupees(r.basePricePaise),
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                Text(
                                                  l.customerPays(formatRupees(r.displayPricePaise)),
                                                  style: const TextStyle(
                                                    fontSize: 10.5,
                                                    color: TnColors.muted,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        TextButton.icon(
                                          onPressed: () => _roomForm(context, ref, vendor.id, h.id),
                                          icon: const Icon(Icons.add),
                                          label: Text(l.addRoomType),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

Future<void> _propertyForm(BuildContext context, WidgetRef ref, VendorResponse vendor) {
  final l = context.l10n;
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final address = TextEditingController();
  String? cityId = vendor.cityId;
  return showFormSheet<void>(
    context,
    l.addProperty,
    Consumer(
      builder: (context, ref, _) {
        final cities = ref.watch(citiesProvider).value ?? const <CityResponse>[];
        return Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: name,
                decoration: InputDecoration(labelText: l.propertyName),
                validator: (v) => requiredText(l, v),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: address,
                decoration: InputDecoration(labelText: l.address),
                validator: (v) => requiredText(l, v),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: cityId,
                decoration: InputDecoration(labelText: l.city),
                items: [for (final c in cities) DropdownMenuItem(value: c.id, child: Text(c.name))],
                onChanged: (v) => cityId = v,
                validator: (v) => v == null ? l.required : null,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  if (!form.currentState!.validate()) return;
                  final city = cities.firstWhere((c) => c.id == cityId);
                  _guard(context, () async {
                    await ref
                        .read(vendorRepositoryProvider)
                        .saveHotel(
                          vendor.id,
                          CreateHotelDto(
                            name: I18nTextDto(en: name.text.trim()),
                            address: address.text.trim(),
                            cityId: city.id,
                            lat: city.lat,
                            lng: city.lng,
                            kind: vendor.type == 'dharamshala' ? 'dharamshala' : 'hotel',
                            isPublished: true,
                          ).toJson(),
                        );
                    ref.invalidate(_hotelsProvider(vendor.id));
                  });
                },
                child: Text(l.save),
              ),
            ],
          ),
        );
      },
    ),
  );
}

Future<void> _roomForm(BuildContext context, WidgetRef ref, String vid, String hotelId) {
  final l = context.l10n;
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final price = TextEditingController();
  final guests = TextEditingController(text: '2');
  final rooms = TextEditingController(text: '5');
  return showFormSheet<void>(
    context,
    l.addRoomType,
    Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: name,
            decoration: InputDecoration(labelText: l.roomName),
            validator: (v) => requiredText(l, v),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: '${l.basePrice} · ${l.perNight}'),
            validator: (v) => rupeesField(l, v),
          ),
          PricePreview(controller: price),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: guests,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l.maxGuests),
                  validator: (v) => intField(l, v, min: 1, max: 20),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: rooms,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l.totalRooms),
                  validator: (v) => intField(l, v, min: 1, max: 500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              _guard(context, () async {
                await ref
                    .read(vendorRepositoryProvider)
                    .addRoomType(
                      vid,
                      hotelId,
                      CreateRoomTypeDto(
                        name: I18nTextDto(en: name.text.trim()),
                        basePricePaise: toPaise(price.text)!,
                        maxGuests: int.parse(guests.text.trim()),
                        totalRooms: int.parse(rooms.text.trim()),
                      ),
                    );
                ref.invalidate(_hotelsProvider(vid));
              });
            },
            child: Text(l.save),
          ),
        ],
      ),
    ),
  );
}

// ───────────────────────── Restaurants ─────────────────────────

class _FoodListings extends ConsumerWidget {
  const _FoodListings({required this.vendor});

  final VendorResponse vendor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final data = ref.watch(_restaurantsProvider(vendor.id));
    return Scaffold(
      body: Column(
        children: [
          DuskHeader(title: l.restaurants, subtitle: l.listingsSub),
          Expanded(
            child: AsyncView(
              value: data,
              onRetry: () => ref.invalidate(_restaurantsProvider(vendor.id)),
              builder: (list) => list.isEmpty
                  ? EmptyState(
                      icon: Icons.restaurant_outlined,
                      message: l.emptyFood,
                      hint: l.emptyFoodHint,
                      actionLabel: l.addRestaurant,
                      onAction: () => _restaurantForm(context, ref, vendor),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                      children: [
                        for (final r in list) ...[
                          PanelCard(
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.asset(
                                    serviceFor('restaurant').image,
                                    width: 64,
                                    height: 50,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Wrap(
                                        spacing: 6,
                                        children: [
                                          if (r.isPureVeg) Pill(l.pureVeg, color: TnColors.success),
                                          if (r.isSatvik) Pill(l.satvik, color: TnColors.accent),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          SectionTitle(
                            l.menu,
                            action: l.addMenuItem,
                            onAction: () => _menuForm(context, ref, vendor.id, r.id),
                          ),
                          for (final m in r.menu ?? const <MenuItemResponse>[])
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: PanelCard(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.crop_square_rounded,
                                      color: TnColors.success,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            m.name,
                                            style: const TextStyle(fontWeight: FontWeight.w600),
                                          ),
                                          Text(
                                            '${m.category}${m.isJain ? ' · ${l.jain}' : ''} · ${l.customerPays(formatRupees(m.displayPricePaise))}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: TnColors.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      formatRupees(m.pricePaise),
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                    Switch(
                                      value: m.isAvailable,
                                      onChanged: (on) async {
                                        try {
                                          await ref.read(vendorRepositoryProvider).updateMenuItem(
                                            vendor.id,
                                            m.id,
                                            {'isAvailable': on},
                                          );
                                          ref.invalidate(_restaurantsProvider(vendor.id));
                                        } on Object catch (e) {
                                          if (context.mounted) {
                                            showSnack(context, errorText(context, e));
                                          }
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _restaurantForm(BuildContext context, WidgetRef ref, VendorResponse vendor) {
  final l = context.l10n;
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final address = TextEditingController();
  var veg = true;
  var satvik = false;
  return showFormSheet<void>(
    context,
    l.addRestaurant,
    Consumer(
      builder: (context, ref, _) {
        final cities = ref.watch(citiesProvider).value ?? const <CityResponse>[];
        return StatefulBuilder(
          builder: (context, setState) => Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: name,
                  decoration: InputDecoration(labelText: l.restaurantName),
                  validator: (v) => requiredText(l, v),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: address,
                  decoration: InputDecoration(labelText: l.address),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: veg,
                  title: Text(l.pureVeg),
                  onChanged: (v) => setState(() => veg = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: satvik,
                  title: Text(l.satvik),
                  onChanged: (v) => setState(() => satvik = v),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () {
                    if (!form.currentState!.validate() || cities.isEmpty) return;
                    final city = cities.firstWhere(
                      (c) => c.id == vendor.cityId,
                      orElse: () => cities.first,
                    );
                    _guard(context, () async {
                      await ref
                          .read(vendorRepositoryProvider)
                          .saveRestaurant(
                            vendor.id,
                            CreateRestaurantDto(
                              name: I18nTextDto(en: name.text.trim()),
                              address: address.text.trim().isEmpty ? null : address.text.trim(),
                              cityId: city.id,
                              lat: city.lat,
                              lng: city.lng,
                              isPureVeg: veg,
                              isSatvik: satvik,
                              acceptsOrders: true,
                              isPublished: true,
                            ).toJson(),
                          );
                      ref.invalidate(_restaurantsProvider(vendor.id));
                    });
                  },
                  child: Text(l.save),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Future<void> _menuForm(BuildContext context, WidgetRef ref, String vid, String restaurantId) {
  final l = context.l10n;
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final category = TextEditingController(text: 'Thali');
  final price = TextEditingController();
  var jain = false;
  return showFormSheet<void>(
    context,
    l.addMenuItem,
    StatefulBuilder(
      builder: (context, setState) => Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: name,
              decoration: InputDecoration(labelText: l.dishName),
              validator: (v) => requiredText(l, v),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: category,
              decoration: InputDecoration(labelText: l.category),
              validator: (v) => requiredText(l, v),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: price,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l.basePrice),
              validator: (v) => rupeesField(l, v),
            ),
            PricePreview(controller: price),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: jain,
              title: Text(l.jain),
              onChanged: (v) => setState(() => jain = v),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                if (!form.currentState!.validate()) return;
                _guard(context, () async {
                  await ref
                      .read(vendorRepositoryProvider)
                      .addMenuItem(
                        vid,
                        restaurantId,
                        CreateMenuItemDto(
                          name: I18nTextDto(en: name.text.trim()),
                          category: category.text.trim(),
                          pricePaise: toPaise(price.text)!,
                          isJain: jain,
                        ),
                      );
                  ref.invalidate(_restaurantsProvider(vid));
                });
              },
              child: Text(l.save),
            ),
          ],
        ),
      ),
    ),
  );
}
