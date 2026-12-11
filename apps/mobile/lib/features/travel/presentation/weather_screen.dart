import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/api_models.dart';
import '../../../core/format/formatters.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../catalog/data/catalog_repository.dart';

typedef TrainQuery = ({String from, String to, String date});

final trainsProvider = FutureProvider.family<TrainSearchResponse, TrainQuery>((ref, q) async {
  return TrainSearchResponse.fromJson(
    await ref
        .watch(apiClientProvider)
        .getJson('/transit/search', query: {'from': q.from, 'to': q.to, 'date': q.date}),
  );
});

/// Five-day forecast with heat/fog/rain advisories, plus trains into Braj
/// (discovery only — booking happens on IRCTC, ADR-0012).
class WeatherScreen extends ConsumerStatefulWidget {
  const WeatherScreen({super.key});

  @override
  ConsumerState<WeatherScreen> createState() => _WeatherScreenState();
}

/// Stations pilgrims travel from most (codes are what the transit API takes).
const _stations = <(String, String)>[
  ('NDLS', 'New Delhi'),
  ('NZM', 'Hazrat Nizamuddin'),
  ('MTJ', 'Mathura Jn'),
  ('AGC', 'Agra Cantt'),
  ('JP', 'Jaipur'),
  ('LKO', 'Lucknow'),
  ('BSB', 'Varanasi'),
  ('CSMT', 'Mumbai CSMT'),
  ('HWH', 'Howrah'),
];

String _stationName(String code) =>
    _stations.firstWhere((s) => s.$1 == code, orElse: () => (code, code)).$2;

IconData _weatherIcon(String c) {
  final s = c.toLowerCase();
  if (s.contains('rain') || s.contains('drizzle')) return Icons.water_drop_rounded;
  if (s.contains('thunder') || s.contains('storm')) return Icons.thunderstorm_rounded;
  if (s.contains('fog') || s.contains('mist') || s.contains('haze')) return Icons.foggy;
  if (s.contains('cloud')) return Icons.cloud_rounded;
  return Icons.wb_sunny_rounded;
}

class _WeatherScreenState extends ConsumerState<WeatherScreen> {
  String _from = 'NDLS';
  String _to = 'MTJ';
  DateTime _date = DateTime.parse(istDateString());
  TrainQuery? _query;

  Future<void> _pickStation(bool from) async {
    final l = context.l10n;
    final code = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: TnColors.paper,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                from ? l.fromStation : l.toStation,
                style: const TextStyle(
                  fontFamily: 'Cormorant',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: TnColors.navy,
                ),
              ),
            ),
            for (final (c, n) in _stations)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: TnColors.saffron.withValues(alpha: 0.12),
                  child: Text(
                    c.length > 3 ? c.substring(0, 3) : c,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: TnColors.accent,
                    ),
                  ),
                ),
                title: Text(n, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(c),
                trailing: (from ? _from : _to) == c
                    ? const Icon(Icons.check_circle_rounded, color: TnColors.success)
                    : null,
                onTap: () => Navigator.pop(ctx, c),
              ),
          ],
        ),
      ),
    );
    if (code != null) setState(() => from ? _from = code : _to = code);
  }

  void _search() =>
      setState(() => _query = (from: _from, to: _to, date: DateFormat('yyyy-MM-dd').format(_date)));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final weather = ref.watch(weatherProvider);
    final q = _query;
    return Scaffold(
      backgroundColor: TnColors.paper,
      appBar: AppBar(
        backgroundColor: TnColors.paper,
        surfaceTintColor: Colors.transparent,
        title: Text(
          l.weatherAndTrains,
          style: const TextStyle(
            fontFamily: 'Cormorant',
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: TnColors.navy,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          AsyncView(
            value: weather,
            onRetry: () => ref.invalidate(weatherProvider),
            builder: (w) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFE9A15F), TnColors.saffron, TnColors.accent],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(color: Color(0x40C9692A), blurRadius: 18, offset: Offset(0, 8)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${w.now.tempC.round()}°',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 52,
                                fontWeight: FontWeight.w900,
                                height: 1,
                              ),
                            ),
                            Text(
                              w.now.description,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '💧 ${w.now.humidityPct.round()}%   💨 ${w.now.windKph.round()} km/h   ↯ ${w.now.feelsLikeC.round()}°',
                              style: const TextStyle(color: Color(0xEEFFFFFF), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Icon(_weatherIcon(w.now.condition), color: Colors.white, size: 76),
                    ],
                  ),
                ),
                for (final a in {for (final a in w.advisories) a.message: a}.values)
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (a.severity == 'warning' ? TnColors.sos : TnColors.navy).withValues(
                        alpha: 0.07,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          a.severity == 'warning'
                              ? Icons.warning_amber_rounded
                              : Icons.info_outline_rounded,
                          color: a.severity == 'warning' ? TnColors.sos : TnColors.navy,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            a.message,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                SizedBox(
                  height: 128,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    children: [
                      for (final d in w.daily)
                        Container(
                          width: 84,
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: TnColors.card,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: TnColors.line),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                DateFormat('EEE', context.lang).format(DateTime.parse(d.date)),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: TnColors.navy,
                                ),
                              ),
                              Icon(_weatherIcon(d.condition), color: TnColors.saffron),
                              Text(
                                '${d.maxC.round()}° / ${d.minC.round()}°',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '☂ ${d.rainChancePct.round()}%',
                                style: const TextStyle(fontSize: 11, color: TnColors.muted),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
            child: Text(
              l.trainsTo,
              style: const TextStyle(
                fontFamily: 'Cormorant',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: TnColors.navy,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: TnColors.card,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(color: Color(0x1A1C3C6B), blurRadius: 18, offset: Offset(0, 6)),
              ],
            ),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    Column(
                      children: [
                        _StationField(
                          label: l.fromStation,
                          code: _from,
                          name: _stationName(_from),
                          icon: Icons.trip_origin_rounded,
                          onTap: () => _pickStation(true),
                        ),
                        const Divider(height: 1, color: TnColors.line),
                        _StationField(
                          label: l.toStation,
                          code: _to,
                          name: _stationName(_to),
                          icon: Icons.location_on_rounded,
                          onTap: () => _pickStation(false),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: IconButton.filledTonal(
                        icon: const Icon(Icons.swap_vert_rounded),
                        onPressed: () => setState(() {
                          final t = _from;
                          _from = _to;
                          _to = t;
                        }),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 1, color: TnColors.line),
                InkWell(
                  onTap: () async {
                    final now = DateTime.parse(istDateString());
                    final d = await showDatePicker(
                      context: context,
                      firstDate: now,
                      lastDate: now.add(const Duration(days: 120)),
                      initialDate: _date,
                    );
                    if (d != null) setState(() => _date = d);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_rounded, color: TnColors.saffron),
                        const SizedBox(width: 12),
                        Text(
                          DateFormat('EEE, d MMM yyyy', context.lang).format(_date),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  icon: const Icon(Icons.search_rounded),
                  label: Text(l.search),
                  onPressed: _search,
                ),
              ],
            ),
          ),
          if (q != null)
            ref
                .watch(trainsProvider(q))
                .when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) => ErrorPanel(error: e),
                  data: (r) => Column(
                    children: [
                      const SizedBox(height: 10),
                      if (r.trains.isEmpty) const EmptyState(icon: Icons.train_outlined),
                      for (final t in r.trains) _TrainCard(t: t),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          r.disclaimer,
                          style: const TextStyle(color: TnColors.muted, fontSize: 12),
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

class _StationField extends StatelessWidget {
  const _StationField({
    required this.label,
    required this.code,
    required this.name,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String code;
  final String name;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Row(
        children: [
          Icon(icon, color: TnColors.navy, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                    color: TnColors.muted,
                  ),
                ),
                Text(
                  '$name  ·  $code',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: TnColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _TrainCard extends StatelessWidget {
  const _TrainCard({required this.t});

  final TrainResponse t;

  @override
  Widget build(BuildContext context) {
    final h = t.durationMin ~/ 60;
    final m = (t.durationMin % 60).round();
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      decoration: BoxDecoration(
        color: TnColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x141C3C6B), blurRadius: 14, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: const BoxDecoration(
              color: TnColors.navy,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                const Icon(Icons.train_rounded, color: TnColors.accentSoft, size: 18),
                const SizedBox(width: 8),
                Text(
                  t.number,
                  style: const TextStyle(color: TnColors.accentSoft, fontWeight: FontWeight.w900),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.departs,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: TnColors.ink,
                      ),
                    ),
                    Text(
                      t.fromCode,
                      style: const TextStyle(color: TnColors.muted, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: [
                        Text(
                          '${h}h ${m}m',
                          style: const TextStyle(
                            fontSize: 12,
                            color: TnColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.circle, size: 7, color: TnColors.navy),
                            Expanded(child: Container(height: 2, color: TnColors.line)),
                            const Icon(Icons.train_rounded, size: 16, color: TnColors.saffron),
                            Expanded(child: Container(height: 2, color: TnColors.line)),
                            const Icon(Icons.circle, size: 7, color: TnColors.saffron),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${t.arrives}${t.arrivalDayOffset > 0 ? ' +${t.arrivalDayOffset}' : ''}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: TnColors.ink,
                      ),
                    ),
                    Text(
                      t.toCode,
                      style: const TextStyle(color: TnColors.muted, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 3),
                    child: Text(
                      days[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: t.runsOn.contains(i + 1)
                            ? TnColors.success
                            : const Color(0x55000000),
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    children: [
                      for (final c in t.classes.take(4))
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: TnColors.paper2,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            c,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: TnColors.navy,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('IRCTC'),
                  onPressed: () =>
                      launchUrl(Uri.parse(t.bookingUrl), mode: LaunchMode.externalApplication),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
