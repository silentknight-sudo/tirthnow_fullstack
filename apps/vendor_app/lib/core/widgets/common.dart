import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../api/api_exception.dart';
import '../theme/app_theme.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get lang => Localizations.localeOf(this).languageCode;
}

/// Loading / error-with-retry / data for an [AsyncValue].
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.builder, this.onRetry});

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncData(:final value) => builder(value),
      AsyncError(:final error) => ErrorPanel(error: error, onRetry: onRetry),
      _ => const Center(
        child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()),
      ),
    };
  }
}

class ErrorPanel extends StatelessWidget {
  const ErrorPanel({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final e = error;
    final message = e is ApiException ? (e.isNetwork ? l.errorOffline : e.message) : l.errorGeneric;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 40, color: TnColors.muted),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
            ],
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 8, 8),
      child: Row(
        children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.message,
    this.icon = Icons.spa_outlined,
    this.hint,
    this.actionLabel,
    this.onAction,
  });

  final String? message;
  final IconData icon;
  final String? hint;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    TnColors.accentSoft.withValues(alpha: 0.35),
                    TnColors.accentSoft.withValues(alpha: 0.08),
                  ],
                ),
                border: Border.all(color: TnColors.accentSoft.withValues(alpha: 0.4)),
              ),
              child: Icon(icon, size: 42, color: TnColors.saffron),
            ),
            const SizedBox(height: 16),
            Text(
              message ?? context.l10n.emptyList,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Cormorant',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: TnColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hint ?? context.l10n.emptyHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: TnColors.muted, height: 1.4),
            ),
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add_rounded),
                label: Text(actionLabel!),
                style: FilledButton.styleFrom(
                  backgroundColor: TnColors.saffron,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Small rounded label.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color = TnColors.accent, this.icon});

  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: color), const SizedBox(width: 4)],
          Text(
            text,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Network image with a calm placeholder (covers often fail on weak signal).
class CoverImage extends StatelessWidget {
  const CoverImage(this.url, {super.key, this.height = 160, this.radius = 18, this.fallbackAsset});

  final String? url;
  final double height;
  final double radius;

  /// Bundled photo shown when there is no cover URL (or it fails to load).
  final String? fallbackAsset;

  @override
  Widget build(BuildContext context) {
    final asset = fallbackAsset;
    final placeholder = asset != null
        ? Image.asset(asset, height: height, width: double.infinity, fit: BoxFit.cover)
        : Container(
            height: height,
            color: TnColors.paper2,
            alignment: const Alignment(0.8, 0),
            // Faint and off to the side so titles laid over the cover stay readable.
            child: Image.asset(
              'assets/images/logo.png',
              height: height * 0.6,
              opacity: const AlwaysStoppedAnimation(0.12),
            ),
          );
    final u = url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: u == null || u.isEmpty
          ? placeholder
          : Image.network(
              u,
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String errorText(BuildContext context, Object e) {
  if (e is ApiException) return e.isNetwork ? context.l10n.errorOffline : e.message;
  return context.l10n.errorGeneric;
}
