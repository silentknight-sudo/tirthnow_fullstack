import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_models.dart';
import '../../../core/widgets/common.dart';
import '../../auth/data/session_controller.dart';
import '../../rewards/data/rewards_repository.dart';
import '../data/bookings_repository.dart';
import '../data/payment_checkout.dart';

/// Guests can browse; bookings need a phone sign-in.
bool requireSignedIn(BuildContext context, WidgetRef ref) {
  final s = ref.read(sessionProvider);
  if (s.signedIn && !s.isGuest) return true;
  showSnack(context, context.l10n.signInToContinue);
  return false;
}

/// Creates the order, opens checkout, verifies the payment, then shows the
/// order. One idempotency key per tap protects against double bookings.
Future<void> placeOrder(
  BuildContext context,
  WidgetRef ref,
  CreateOrderDto dto, {
  String? description,
}) async {
  if (!requireSignedIn(context, ref)) return;
  final repo = ref.read(bookingsRepositoryProvider);
  final key = ApiClient.newIdempotencyKey();
  try {
    final useCoins = await _askUseCoins(context, ref);
    if (useCoins == null || !context.mounted) return;
    if (useCoins) {
      final json = jsonDecode(jsonEncode(dto.toJson())) as Map<String, dynamic>;
      dto = CreateOrderDto.fromJson({...json, 'useCoins': true});
    }
    final created = await repo.createOrder(dto, idempotencyKey: key);
    if (useCoins) ref.invalidate(rewardsProvider);
    if (!context.mounted) return;
    final intent = created.payment;
    if (intent != null) {
      await payForOrder(context, ref, created.order.id, intent, description: description);
    }
    ref.invalidate(ordersProvider);
    final path = created.order.type == 'cab' ? '/book/ride' : '/book/orders';
    if (context.mounted) await context.push('$path/${created.order.id}');
  } on Object catch (e) {
    if (context.mounted) showSnack(context, errorText(context, e));
  }
}

/// With coins in the wallet, asks whether to use them (they pay part of the
/// platform fee; 1 coin = 1 paisa). Returns null when the user backs out.
Future<bool?> _askUseCoins(BuildContext context, WidgetRef ref) async {
  final RewardSummaryResponse? wallet;
  try {
    wallet = await ref.read(rewardsProvider.future);
  } on Object {
    return false;
  }
  final coins = wallet?.balance.toInt() ?? 0;
  if (coins <= 0 || !context.mounted) return false;
  final l = context.l10n;
  return showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.monetization_on_rounded, size: 40, color: Color(0xFFF2A100)),
            const SizedBox(height: 8),
            Text(
              l.walletUseCoinsTitle(coins),
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(l.walletUseCoinsBody, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.walletUseCoinsYes),
            ),
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.walletUseCoinsNo)),
          ],
        ),
      ),
    ),
  );
}

/// Opens the gateway for a pending order and verifies the result with the API.
Future<bool> payForOrder(
  BuildContext context,
  WidgetRef ref,
  String orderId,
  PaymentIntentResponse intent, {
  String? description,
}) async {
  final l = context.l10n;
  final result = await ref
      .read(paymentCheckoutProvider)
      .open(context, intent, description: description);
  if (!context.mounted) return false;
  if (!result.ok) {
    showSnack(context, l.paymentFailed);
    return false;
  }
  try {
    await ref
        .read(bookingsRepositoryProvider)
        .verifyPayment(
          orderId,
          VerifyPaymentDto(
            providerOrderId: intent.providerOrderId,
            providerPaymentId: result.providerPaymentId!,
            signature: result.signature!,
          ),
          idempotencyKey: ApiClient.newIdempotencyKey(),
        );
    ref
      ..invalidate(orderProvider(orderId))
      ..invalidate(ordersProvider);
    if (context.mounted) showSnack(context, l.paymentSuccess);
    return true;
  } on Object catch (e) {
    if (context.mounted) showSnack(context, errorText(context, e));
    return false;
  }
}
