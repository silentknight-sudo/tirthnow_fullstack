import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_models.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';

/// Sankalp categories (shared catalogue from the API, ADR-0022).
final _categoriesProvider = FutureProvider<List<SankalpCategoryResponse>>((ref) async {
  final list = await ref.watch(apiClientProvider).getList('/sankalp/categories');
  return list.map(SankalpCategoryResponse.fromJson).toList();
});

final _mantrasProvider = FutureProvider.family<List<SankalpMantraResponse>, String>((
  ref,
  vid,
) async {
  final list = await ref.watch(apiClientProvider).getList('/vendors/$vid/sankalp-mantras');
  return list.map(SankalpMantraResponse.fromJson).toList();
});

/// Sankalp Mantra management: which mantra, jaap count and pandit go with
/// each sankalp category the pilgrim can choose.
class SankalpMantrasScreen extends ConsumerStatefulWidget {
  const SankalpMantrasScreen({super.key, required this.vendorId});
  final String vendorId;

  @override
  ConsumerState<SankalpMantrasScreen> createState() => _SankalpMantrasScreenState();
}

class _SankalpMantrasScreenState extends ConsumerState<SankalpMantrasScreen> {
  int _tab = 0; // all, active, archived
  String _q = '';

  String _catName(List<SankalpCategoryResponse> cats, String key) {
    final c = cats.where((c) => c.key == key).firstOrNull;
    if (c == null) return key;
    return context.lang == 'hi' ? c.hi : c.en;
  }

  Future<void> _edit(SankalpMantraResponse? m) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _MantraSheet(vendorId: widget.vendorId, mantra: m),
    );
    if (saved == true) ref.invalidate(_mantrasProvider(widget.vendorId));
  }

  Future<void> _delete(SankalpMantraResponse m) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.skDelete),
        content: Text(m.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(MaterialLocalizations.of(c).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(MaterialLocalizations.of(c).deleteButtonTooltip),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref
          .read(apiClientProvider)
          .delete('/vendors/${widget.vendorId}/sankalp-mantras/${m.id}');
      ref.invalidate(_mantrasProvider(widget.vendorId));
    } on Object catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cats = ref.watch(_categoriesProvider).value ?? const <SankalpCategoryResponse>[];
    return Scaffold(
      backgroundColor: PColors.canvas,
      appBar: AppBar(title: Text(l.skTitle)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: PColors.goldDeep,
        foregroundColor: Colors.white,
        onPressed: () => _edit(null),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.skAdd),
      ),
      body: AsyncView(
        value: ref.watch(_mantrasProvider(widget.vendorId)),
        onRetry: () => ref.invalidate(_mantrasProvider(widget.vendorId)),
        builder: (all) {
          final active = all.where((m) => m.isActive).length;
          final q = _q.toLowerCase();
          final list = all.where((m) {
            if (_tab == 1 && !m.isActive) return false;
            if (_tab == 2 && m.isActive) return false;
            if (q.isEmpty) return true;
            return '${m.name} ${m.mantraText} ${_catName(cats, m.category)} ${m.panditName ?? ''}'
                .toLowerCase()
                .contains(q);
          }).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              Row(
                children: [
                  _Stat(label: l.skTotal, value: all.length, color: PColors.indigo),
                  const SizedBox(width: 8),
                  _Stat(label: l.skActive, value: active, color: PColors.up),
                  const SizedBox(width: 8),
                  _Stat(label: l.skArchived, value: all.length - active, color: TnColors.muted),
                ],
              ),
              const SizedBox(height: 12),
              SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: 0, label: Text(l.skAll)),
                  ButtonSegment(value: 1, label: Text(l.skActive)),
                  ButtonSegment(value: 2, label: Text(l.skArchived)),
                ],
                selected: {_tab},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _tab = s.first),
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => _q = v.trim()),
                decoration: InputDecoration(
                  hintText: l.skSearch,
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: EmptyState(message: l.skEmpty),
                )
              else
                for (final m in list)
                  _MantraTile(
                    mantra: m,
                    category: _catName(cats, m.category),
                    onEdit: () => _edit(m),
                    onDelete: () => _delete(m),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE7DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color),
          ),
          Text(label, style: const TextStyle(fontSize: 12, color: TnColors.muted)),
        ],
      ),
    ),
  );
}

class _MantraTile extends StatelessWidget {
  const _MantraTile({
    required this.mantra,
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });
  final SankalpMantraResponse mantra;
  final String category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final m = mantra;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDE7DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: PColors.goldDeep,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: m.isActive ? const Color(0xFFE3F5E6) : const Color(0xFFF1F3F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  m.isActive ? l.skActive : l.skArchived,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: m.isActive ? PColors.up : TnColors.muted,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded, size: 20, color: PColors.indigo),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Color(0xFFD9363E)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            m.name,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: PColors.indigo,
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              m.mantraText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.repeat_rounded, size: 15, color: TnColors.muted),
              const SizedBox(width: 4),
              Text(
                l.skJapN('${m.japCount.toInt()}'),
                style: const TextStyle(fontSize: 12, color: TnColors.muted),
              ),
              if ((m.panditName ?? '').isNotEmpty) ...[
                const SizedBox(width: 12),
                const Icon(Icons.person_rounded, size: 15, color: TnColors.muted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    m.panditName!,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: TnColors.muted),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _MantraSheet extends ConsumerStatefulWidget {
  const _MantraSheet({required this.vendorId, this.mantra});
  final String vendorId;
  final SankalpMantraResponse? mantra;

  @override
  ConsumerState<_MantraSheet> createState() => _MantraSheetState();
}

class _MantraSheetState extends ConsumerState<_MantraSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.mantra?.name);
  late final _text = TextEditingController(text: widget.mantra?.mantraText);
  late final _meaning = TextEditingController(text: widget.mantra?.meaning);
  late final _jap = TextEditingController(text: '${widget.mantra?.japCount.toInt() ?? 108}');
  late final _pandit = TextEditingController(text: widget.mantra?.panditName);
  late String? _category = widget.mantra?.category;
  late bool _active = widget.mantra?.isActive ?? true;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _text, _meaning, _jap, _pandit]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final body = <String, Object?>{
      'category': _category,
      'name': _name.text.trim(),
      'mantraText': _text.text.trim(),
      'meaning': _meaning.text.trim().isEmpty ? null : _meaning.text.trim(),
      'japCount': int.parse(_jap.text),
      'panditName': _pandit.text.trim().isEmpty ? null : _pandit.text.trim(),
      'isActive': _active,
    }..removeWhere((_, v) => v == null);
    final api = ref.read(apiClientProvider);
    try {
      final m = widget.mantra;
      if (m == null) {
        await api.post('/vendors/${widget.vendorId}/sankalp-mantras', body: body);
      } else {
        await api.patch('/vendors/${widget.vendorId}/sankalp-mantras/${m.id}', body: body);
      }
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showSnack(context, errorText(context, e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cats = ref.watch(_categoriesProvider).value ?? const <SankalpCategoryResponse>[];
    String? req(String? v) => (v ?? '').trim().isEmpty ? l.skRequired : null;
    InputDecoration dec(String label) => InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.mantra == null ? l.skAdd : l.skEdit,
                style: const TextStyle(
                  fontFamily: 'Cormorant',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: PColors.indigo,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: dec(l.skCategory),
                items: [
                  for (final c in cats)
                    DropdownMenuItem(value: c.key, child: Text(context.lang == 'hi' ? c.hi : c.en)),
                ],
                validator: req,
                onChanged: (v) => setState(() => _category = v),
              ),
              const SizedBox(height: 10),
              TextFormField(controller: _name, decoration: dec(l.skName), validator: req),
              const SizedBox(height: 10),
              TextFormField(
                controller: _text,
                decoration: dec(l.skText),
                minLines: 2,
                maxLines: 4,
                validator: req,
              ),
              const SizedBox(height: 10),
              TextFormField(controller: _meaning, decoration: dec(l.skMeaning), maxLines: 3),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _jap,
                      decoration: dec(l.skJap),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return (n == null || n < 1 || n > 1000000) ? l.skRequired : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(controller: _pandit, decoration: dec(l.skPandit)),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _active,
                onChanged: (v) => setState(() => _active = v),
                title: Text(l.skStatus),
              ),
              const SizedBox(height: 6),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: PColors.goldDeep,
                  minimumSize: const Size.fromHeight(50),
                ),
                onPressed: _busy ? null : _save,
                child: Text(l.skSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
