import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../vendor/data/vendor_repository.dart';
import 'kyc_screen.dart' show DocTile;

/// Business documents after activation: status of each KYC document, and an FSSAI licence
/// a live store or restaurant can add later (needed for food listings).
class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  bool _busy = false;

  Future<void> _addFssai(String vendorId) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2000,
      imageQuality: 85,
    );
    if (picked == null) return;
    setState(() => _busy = true);
    try {
      final repo = ref.read(vendorRepositoryProvider);
      final mime =
          picked.mimeType ??
          (picked.name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg');
      final mediaId = await repo.upload('kyc_document', await picked.readAsBytes(), mime);
      await repo.addKyc(vendorId, 'fssai', mediaId);
      ref.invalidate(myVendorProvider);
      if (mounted) showSnack(context, context.l10n.saved);
    } on Object catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = ref.watch(myVendorProvider).value;
    if (v == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final hasFssai = v.kycDocuments.any((d) => d.docType == 'fssai' && d.status != 'rejected');
    final sellsFood = v.type == 'store' || v.type == 'restaurant';
    return Scaffold(
      appBar: AppBar(title: Text(l.docsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (v.kycDocuments.isEmpty) EmptyState(message: l.docsNone),
          for (final d in v.kycDocuments)
            DocTile(docType: d.docType, doc: d, busy: false, onUpload: null),
          if (sellsFood && !hasFssai) ...[
            const SizedBox(height: 8),
            Text(l.docsFssaiHint, style: const TextStyle(color: TnColors.muted, fontSize: 12.5)),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _busy ? null : () => _addFssai(v.id),
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_rounded),
              label: Text(l.docsAddFssai),
            ),
          ],
        ],
      ),
    );
  }
}
