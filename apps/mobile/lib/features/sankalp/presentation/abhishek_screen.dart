import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_models.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../bookings/data/bookings_repository.dart';
import '../../bookings/presentation/checkout_flow.dart';
import '../data/sankalp_repository.dart';

const _art = 'assets/images/giriraj_abhishek.jpg';

/// Giriraj Ji Abhishek Seva at Danghati Mandir (experience kind `abhishek`):
/// what is included, the package price and a date / time + name sheet.
class AbhishekScreen extends ConsumerWidget {
  const AbhishekScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF3),
      body: AsyncView(
        value: ref.watch(abhishekServicesProvider),
        onRetry: () => ref.invalidate(abhishekServicesProvider),
        builder: (list) {
          final x = list.isEmpty ? null : list.first;
          return CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: _Hero()),
              if (x == null)
                SliverFillRemaining(child: EmptyState(message: l.abhNone))
              else
                SliverToBoxAdapter(child: _Body(x: x)),
            ],
          );
        },
      ),
      bottomNavigationBar: Builder(
        builder: (context) {
          final list = ref.watch(abhishekServicesProvider).value ?? const [];
          if (list.isEmpty) return const SizedBox.shrink();
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: TnColors.navy,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: () async {
                  final dto = await showModalBottomSheet<CreateOrderDto>(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    builder: (_) => _BookSheet(x: list.first),
                  );
                  if (dto != null && context.mounted) {
                    await placeOrder(context, ref, dto, description: list.first.title);
                  }
                },
                icon: const Icon(Icons.calendar_month_rounded),
                label: Text(
                  '${l.abhBook}  →',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SizedBox(
      height: 250,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(_art, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x401C3C6B), Color(0xF01C3C6B)],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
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
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.place_rounded, color: Colors.white, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                l.abhPlace,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l.abhTitle,
                          style: const TextStyle(
                            fontFamily: 'Cormorant',
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l.abhDeity,
                          style: const TextStyle(color: Color(0xFFFFD8A8), fontSize: 14),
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
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.x});
  final ExperienceResponse x;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final price = formatRupees(x.displayPricePaise.toInt());
    final included = <(IconData, Color, String)>[
      (Icons.water_drop_rounded, const Color(0xFF1971C2), l.abhGanga),
      (Icons.rice_bowl_rounded, const Color(0xFFB7791F), l.abhRabdi),
      (Icons.spa_rounded, const Color(0xFFD6336C), l.abhItar),
      (Icons.live_tv_rounded, const Color(0xFFD9363E), l.abhLive),
      (Icons.videocam_rounded, const Color(0xFF5F3DC4), l.abhRecording),
      (Icons.redeem_rounded, const Color(0xFFE8590C), l.abhPrasad),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.abhSub, style: const TextStyle(fontSize: 14, height: 1.4, color: TnColors.ink)),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(colors: [Color(0xFFFFF1E2), Color(0xFFFFE3C7)]),
              border: Border.all(color: const Color(0xFFF2C38B)),
            ),
            child: Column(
              children: [
                Text(l.abhFrom, style: const TextStyle(color: TnColors.muted, fontSize: 13)),
                Text(
                  price,
                  style: const TextStyle(
                    fontFamily: 'Cormorant',
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    color: TnColors.navy,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.spa_rounded, color: TnColors.saffron, size: 20),
              const SizedBox(width: 8),
              Text(
                l.abhIncluded,
                style: const TextStyle(
                  fontFamily: 'Cormorant',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: TnColors.navy,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.spa_rounded, color: TnColors.saffron, size: 20),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.05,
            children: [
              for (final (icon, color, label) in included)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEFE5D3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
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
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: TnColors.saffron, width: 1.6),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: TnColors.saffron, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.abhPackage,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: TnColors.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l.abhPackageSub,
                        style: const TextStyle(fontSize: 12, color: TnColors.muted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: TnColors.navy,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    price,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Trust(Icons.temple_hindu_rounded, l.abhAtTemple),
              _Trust(Icons.verified_user_rounded, l.abhSecure),
              _Trust(Icons.event_available_rounded, l.abhPickDate),
            ],
          ),
        ],
      ),
    );
  }
}

class _Trust extends StatelessWidget {
  const _Trust(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Icon(icon, color: TnColors.saffron, size: 24),
        const SizedBox(height: 4),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: TnColors.ink, height: 1.2),
        ),
      ],
    ),
  );
}

/// Date, time and devotee name, then checkout.
class _BookSheet extends ConsumerStatefulWidget {
  const _BookSheet({required this.x});
  final ExperienceResponse x;

  @override
  ConsumerState<_BookSheet> createState() => _BookSheetState();
}

class _BookSheetState extends ConsumerState<_BookSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _gotra = TextEditingController();
  String? _day;
  SlotResponse? _slot;

  @override
  void dispose() {
    _name.dispose();
    _gotra.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final detail = ref.watch(experienceProvider(widget.x.id)).value;
    final slots = (detail?.slots ?? const <SlotResponse>[]).where((s) => s.remaining > 0);
    final byDay = <String, List<SlotResponse>>{};
    for (final s in slots) {
      (byDay[formatIstDate(DateTime.parse(s.startsAt), locale: context.lang)] ??= []).add(s);
    }
    final day = _day ?? (byDay.isEmpty ? null : byDay.keys.first);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.abhPickDate,
                style: const TextStyle(
                  fontFamily: 'Cormorant',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: TnColors.navy,
                ),
              ),
              const SizedBox(height: 10),
              if (detail == null)
                const Center(child: CircularProgressIndicator())
              else if (byDay.isEmpty)
                EmptyState(message: l.panditNoSlots)
              else ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in byDay.keys.take(10))
                      ChoiceChip(
                        label: Text(d),
                        selected: d == day,
                        onSelected: (_) => setState(() {
                          _day = d;
                          _slot = null;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(l.sankalpTime, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in byDay[day]!)
                      ChoiceChip(
                        avatar: const Icon(Icons.schedule_rounded, size: 16),
                        label: Text(formatIstTime(DateTime.parse(s.startsAt))),
                        selected: _slot?.id == s.id,
                        onSelected: (_) => setState(() => _slot = s),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              TextFormField(
                controller: _name,
                maxLength: 80,
                decoration: InputDecoration(
                  labelText: l.sankalpName,
                  counterText: '',
                  border: const OutlineInputBorder(),
                ),
                validator: (v) => (v ?? '').trim().length < 2 ? l.sankalpName : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _gotra,
                maxLength: 80,
                decoration: InputDecoration(
                  labelText: l.sankalpGotra,
                  counterText: '',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: TnColors.saffron,
                  minimumSize: const Size.fromHeight(50),
                ),
                onPressed: () {
                  if (!_form.currentState!.validate()) return;
                  if (_slot == null) {
                    showSnack(context, l.sankalpPickSlot);
                    return;
                  }
                  final notes = [
                    '${l.sankalpNotesName}: ${_name.text.trim()}',
                    if (_gotra.text.trim().isNotEmpty) '${l.sankalpGotra}: ${_gotra.text.trim()}',
                  ].join('\n');
                  Navigator.pop(
                    context,
                    CreateOrderDto(
                      type: 'experience',
                      experience: ExperienceOrderDto(
                        slotId: _slot!.id,
                        seats: 1,
                        mode: 'at_temple',
                        notes: notes,
                      ),
                    ),
                  );
                },
                child: Text(
                  '${l.abhBook} · ${formatRupees(widget.x.displayPricePaise.toInt())}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
