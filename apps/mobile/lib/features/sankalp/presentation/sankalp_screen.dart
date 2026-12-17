import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_models.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';

import '../../../core/widgets/common.dart';
import '../../bookings/data/bookings_repository.dart';
import '../../bookings/presentation/checkout_flow.dart';
import '../data/sankalp_repository.dart';

/// Sankalp Seva: choose a sankalp, see the mantra the pandit will chant,
/// fill name / gotra / wish, pick a date and book (experience order).
class SankalpScreen extends ConsumerStatefulWidget {
  const SankalpScreen({super.key});

  @override
  ConsumerState<SankalpScreen> createState() => _SankalpScreenState();
}

class _SankalpScreenState extends ConsumerState<SankalpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _gotra = TextEditingController();
  final _wish = TextEditingController();
  String? _serviceId;
  String _category = 'manokamna';
  String? _day;
  SlotResponse? _slot;

  @override
  void dispose() {
    _name.dispose();
    _gotra.dispose();
    _wish.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF3),
      body: AsyncView(
        value: ref.watch(sankalpServicesProvider),
        onRetry: () => ref.invalidate(sankalpServicesProvider),
        builder: (services) {
          final service = services.isEmpty
              ? null
              : services.firstWhere((s) => s.id == _serviceId, orElse: () => services.first);
          return CustomScrollView(
            slivers: [
              _Hero(onBack: () => Navigator.of(context).maybePop()),
              if (service == null)
                SliverFillRemaining(child: EmptyState(message: l.sankalpNone))
              else
                SliverToBoxAdapter(child: _body(services, service)),
            ],
          );
        },
      ),
      bottomNavigationBar: _bottom(),
    );
  }

  Widget? _bottom() {
    final services = ref.watch(sankalpServicesProvider).value ?? const [];
    if (services.isEmpty) return null;
    final service = services.firstWhere((s) => s.id == _serviceId, orElse: () => services.first);
    final l = context.l10n;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x141C3C6B), blurRadius: 12, offset: Offset(0, -3))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.sankalpFee,
                        style: const TextStyle(fontSize: 12, color: TnColors.muted),
                      ),
                      Text(
                        formatRupees(service.displayPricePaise.toInt()),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: TnColors.navy,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: TnColors.saffron,
                    minimumSize: const Size(160, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => _book(service),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(
                    l.sankalpContinue,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.verified_user_rounded, size: 14, color: Color(0xFF2F9E44)),
                const SizedBox(width: 4),
                Text(l.sankalpTrust, style: const TextStyle(fontSize: 11, color: TnColors.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _book(ExperienceResponse service) {
    final l = context.l10n;
    if (!_form.currentState!.validate()) return;
    if (_slot == null) {
      showSnack(context, l.sankalpPickSlot);
      return;
    }
    final notes = [
      '${l.sankalpNotesName}: ${_name.text.trim()}',
      if (_gotra.text.trim().isNotEmpty) '${l.sankalpGotra}: ${_gotra.text.trim()}',
      if (_wish.text.trim().isNotEmpty) '${l.sankalpWish}: ${_wish.text.trim()}',
    ].join('\n');
    placeOrder(
      context,
      ref,
      CreateOrderDto(
        type: 'experience',
        experience: ExperienceOrderDto(
          slotId: _slot!.id,
          seats: 1,
          mode: 'at_temple',
          sankalpCategory: _category,
          notes: notes,
        ),
      ),
      description: service.title,
    );
  }

  Widget _body(List<ExperienceResponse> services, ExperienceResponse service) {
    final l = context.l10n;
    final cats = ref.watch(sankalpCategoriesProvider).value ?? const <SankalpCategoryResponse>[];
    final mantras = ref.watch(sankalpMantrasProvider(service.vendorId)).value ?? const [];
    final mantra = mantras.where((m) => m.category == _category).firstOrNull;
    return Form(
      key: _form,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _AbhishekCard(),
            const SizedBox(height: 16),
            if (services.length > 1) ...[
              _Heading(l.sankalpChooseService),
              SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: services.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final s = services[i];
                    final on = s.id == service.id;
                    return _Pill(
                      selected: on,
                      onTap: () => setState(() {
                        _serviceId = s.id;
                        _day = null;
                        _slot = null;
                      }),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: on ? Colors.white : TnColors.ink,
                            ),
                          ),
                          Text(
                            '${s.vendorName ?? ''} · ${formatRupees(s.displayPricePaise.toInt())}',
                            style: TextStyle(
                              fontSize: 11,
                              color: on ? Colors.white70 : TnColors.muted,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
            _Heading(l.sankalpChoose),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.82,
              children: [
                for (final c in cats)
                  _CategoryTile(
                    label: context.lang == 'hi' ? c.hi : c.en,
                    keyName: c.key,
                    selected: c.key == _category,
                    onTap: () => setState(() => _category = c.key),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _MantraCard(mantra: mantra),
            const SizedBox(height: 18),
            _Heading(l.sankalpDetails),
            _Field(
              controller: _name,
              label: l.sankalpName,
              icon: Icons.person_rounded,
              validator: (v) => (v ?? '').trim().length < 2 ? l.sankalpName : null,
            ),
            _Field(controller: _gotra, label: l.sankalpGotra, icon: Icons.account_tree_rounded),
            _Field(
              controller: _wish,
              label: l.sankalpWish,
              icon: Icons.edit_note_rounded,
              maxLines: 3,
            ),
            const SizedBox(height: 6),
            _slots(service),
          ],
        ),
      ),
    );
  }

  Widget _slots(ExperienceResponse service) {
    final l = context.l10n;
    final detail = ref.watch(experienceProvider(service.id)).value;
    final slots = (detail?.slots ?? const <SlotResponse>[]).where((s) => s.remaining > 0).toList();
    if (detail == null) return const Center(child: CircularProgressIndicator());
    if (slots.isEmpty) return EmptyState(message: l.panditNoSlots);
    final byDay = <String, List<SlotResponse>>{};
    for (final s in slots) {
      (byDay[formatIstDate(DateTime.parse(s.startsAt), locale: context.lang)] ??= []).add(s);
    }
    final day = _day ?? byDay.keys.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.sankalpDate, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: byDay.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final d = byDay.keys.elementAt(i);
              return _Pill(
                selected: d == day,
                onTap: () => setState(() {
                  _day = d;
                  _slot = null;
                }),
                child: Text(
                  d,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: d == day ? Colors.white : TnColors.ink,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Text(l.sankalpTime, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in byDay[day]!)
              ChoiceChip(
                avatar: const Icon(Icons.schedule_rounded, size: 16),
                label: Text(formatIstTime(DateTime.parse(s.startsAt))),
                selected: _slot?.id == s.id,
                selectedColor: const Color(0xFFFFE3C7),
                onSelected: (_) => setState(() => _slot = s),
              ),
          ],
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 230,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/temples/daan-ghati-temple.jpg', fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x661C3C6B), Color(0xF21C3C6B)],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: TnColors.saffron,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              '🙏 श्री गिरिराज जी',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l.sankalpTitle,
                            style: const TextStyle(
                              fontFamily: 'Cormorant',
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l.sankalpTagline,
                            style: const TextStyle(color: Colors.white70, fontSize: 13),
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
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: TnColors.saffron,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontFamily: 'Cormorant',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: TnColors.navy,
          ),
        ),
      ],
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.selected, required this.onTap, required this.child});
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? TnColors.navy : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: selected ? TnColors.navy : const Color(0xFFEADFCB)),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Center(child: child),
      ),
    ),
  );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.keyName,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final String keyName;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = sankalpIcon(keyName);
    return Material(
      color: selected ? const Color(0xFFFFF1E2) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? TnColors.saffron : const Color(0xFFEFE5D3),
          width: selected ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.15,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                        color: TnColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Positioned(
                top: 4,
                right: 4,
                child: Icon(Icons.check_circle_rounded, size: 16, color: TnColors.saffron),
              ),
          ],
        ),
      ),
    );
  }
}

class _MantraCard extends StatelessWidget {
  const _MantraCard({required this.mantra});
  final SankalpMantraResponse? mantra;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final m = mantra;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [TnColors.navy, Color(0xFF2B5291)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('ॐ', style: TextStyle(fontSize: 22, color: Color(0xFFFFC078))),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.sankalpMantraTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              if (m != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: TnColors.saffron,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    l.sankalpJapCount('${m.japCount.toInt()}'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (m == null)
            Text(l.sankalpNoMantra, style: const TextStyle(color: Colors.white70, fontSize: 13))
          else ...[
            Text(
              m.name,
              style: const TextStyle(
                color: Color(0xFFFFC078),
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              m.mantraText,
              style: const TextStyle(
                fontFamily: 'TiroDevanagari',
                color: Colors.white,
                fontSize: 15,
                height: 1.5,
              ),
            ),
            if ((m.meaning ?? '').isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(m.meaning!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
            if ((m.panditName ?? '').isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.person_pin_rounded, color: Colors.white70, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    l.sankalpByPandit(m.panditName!),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
    this.maxLines = 1,
  });
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final int maxLines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      maxLength: maxLines > 1 ? 300 : 80,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        prefixIcon: Icon(icon, color: TnColors.saffron),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEADFCB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEADFCB)),
        ),
      ),
    ),
  );
}

/// Entry to Giriraj Ji Abhishek Seva (Danghati Mandir).
class _AbhishekCard extends StatelessWidget {
  const _AbhishekCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFF2C38B), width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/abhishek'),
        child: Row(
          children: [
            Image.asset(
              'assets/images/giriraj_abhishek.jpg',
              width: 96,
              height: 92,
              fit: BoxFit.cover,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.abhTitle,
                    style: const TextStyle(
                      fontFamily: 'Cormorant',
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: TnColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(l.abhCard, style: const TextStyle(fontSize: 12, color: TnColors.muted)),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 10),
              child: Icon(Icons.chevron_right_rounded, color: TnColors.saffron),
            ),
          ],
        ),
      ),
    );
  }
}
