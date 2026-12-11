import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tirth_now/core/providers.dart';
import 'package:tirth_now/core/router/app_router.dart';
import 'package:tirth_now/core/storage/token_store.dart';
import 'package:tirth_now/core/theme/app_theme.dart';
import 'package:tirth_now/features/ai/presentation/planner_screen.dart';
import 'package:tirth_now/features/auth/data/session_controller.dart';
import 'package:tirth_now/features/bookings/presentation/hotels_screens.dart';
import 'package:tirth_now/features/bookings/presentation/orders_screens.dart';
import 'package:tirth_now/features/catalog/presentation/temple_detail_screen.dart';
import 'package:tirth_now/features/catalog/presentation/temples_screen.dart';
import 'package:tirth_now/features/home/presentation/home_screen.dart';
import 'package:tirth_now/features/profile/presentation/contacts_screen.dart';
import 'package:tirth_now/features/trips/presentation/family_screen.dart';
import 'package:tirth_now/l10n/app_localizations.dart';

import '../features/guide_test.dart' show SignedIn;

void main() {
  testWidgets('pushed screens are visible on top of My Trips', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final errors = <String>[];
    final old = FlutterError.onError;
    FlutterError.onError = (d) => errors.add(d.exceptionAsString());
    addTearDown(() => FlutterError.onError = old);
    final c = ProviderContainer(
      overrides: [
        tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
        sessionProvider.overrideWith(SignedIn.new),
      ],
    );
    final router = c.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp.router(
          theme: TnTheme.light(),
          routerConfig: router,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final targets = <String, Type>{
      '/guide/planner': PlannerScreen,
      '/book/orders': OrdersScreen,
      '/book/hotels': HotelsScreen,
      '/trips/family': FamilyScreen,
      '/temples': TemplesScreen,
      '/profile/contacts': ContactsScreen,
      '/temples/banke-bihari': TempleDetailScreen,
    };
    final failures = <String>[];
    for (final e in targets.entries) {
      // Same path as the app: Home tab, then My Trips on top, then the button.
      router.go('/');
      await tester.pump(const Duration(milliseconds: 500));
      unawaited(router.push('/trips'));
      await tester.pump(const Duration(milliseconds: 500));
      unawaited(router.push(e.key));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      // The pushed screen must be the top route, not hidden under My Trips.
      final top = find.byType(e.value).hitTestable();
      if (top.evaluate().isEmpty) failures.add(e.key);
    }
    router.go('/book');
    await tester.pump(const Duration(milliseconds: 500));
    if (find.byType(HomeScreen).evaluate().isEmpty) failures.add('/book redirect');
    FlutterError.onError = old;
    expect(failures, isEmpty);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
    expect(errors.where((e) => !e.contains('overflowed') && !e.contains('ListTile')), isEmpty);
  });
}

void unawaited(Future<Object?> f) {}
