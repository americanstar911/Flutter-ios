import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:margiela_store/app.dart';
import 'package:margiela_store/providers/cart_provider.dart';
import 'package:margiela_store/screens/cart_screen.dart';
import 'package:margiela_store/screens/checkout_screen.dart';
import 'package:margiela_store/screens/detail_screen.dart';
import 'package:margiela_store/services/product_service.dart';
import 'package:margiela_store/widgets/product_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Serves api/products.json (same format as the API) without network.
ProductService fakeService({bool fail = false}) => ProductService(
  client: MockClient((request) async {
    if (fail) return http.Response('oops', 500);
    return http.Response(File('api/products.json').readAsStringSync(), 200);
  }),
);

void main() {
  testWidgets('feed -> detail -> cart -> checkout', (tester) async {
    SharedPreferences.setMockInitialValues({'registration_complete': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(createApp(prefs, service: fakeService()));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsNWidgets(4)); // TABI category
    await tester.tap(find.byType(ProductCard).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('38'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('38'));
    await tester.pump();
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();
    // Wait for the SnackBar to hide.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cart'));
    await tester.pumpAndSettle();
    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.text('\$1090'), findsNWidgets(2)); // item + subtotal
    await tester.tap(find.text('Continue to delivery'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckoutScreen), findsOneWidget);
  });

  testWidgets('API error shows Retry button', (tester) async {
    SharedPreferences.setMockInitialValues({'registration_complete': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(createApp(prefs, service: fakeService(fail: true)));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);
  });

  testWidgets('kill and restart keeps cart and favorites', (tester) async {
    SharedPreferences.setMockInitialValues({'registration_complete': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(createApp(prefs, service: fakeService()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmark product').first);
    await tester.tap(find.byType(ProductCard).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('40'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('40'));
    await tester.pump();
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();
    // Wait for the SnackBar to hide.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Restart the app with the same storage.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(createApp(prefs, service: fakeService()));
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget); // cart badge
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);
  });

  testWidgets('dark mode survives restart', (tester) async {
    SharedPreferences.setMockInitialValues({'registration_complete': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(createApp(prefs, service: fakeService()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Dark mode'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(createApp(prefs, service: fakeService()));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  // Any RenderFlex overflow fails these tests.
  const sizes = {
    'iPhone SE': Size(320, 568),
    'iPhone 15': Size(393, 852),
    'landscape': Size(568, 320),
    'iPad': Size(1024, 1366),
  };
  for (final entry in sizes.entries) {
    testWidgets('no overflow on ${entry.key}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = entry.value;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({'registration_complete': true});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(createApp(prefs, service: fakeService()));
      await tester.pumpAndSettle();

      // In landscape the card is taller than the screen, so tap the title.
      await tester.ensureVisible(find.text('TABI BABOUCHES'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('TABI BABOUCHES'));
      await tester.pumpAndSettle();
      final detailList = find.descendant(
        of: find.byType(DetailScreen),
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      );
      await tester.scrollUntilVisible(
        find.text('41'),
        200,
        scrollable: detailList,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('41'));
      await tester.pump();
      await tester.tap(find.text('Add to Cart'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Cart'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue to delivery'));
      await tester.pumpAndSettle();
      expect(find.byType(CheckoutScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('registration screen fits iPhone SE', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(createApp(prefs, service: fakeService()));
    await tester.pumpAndSettle();
    expect(find.text('Create your profile'), findsOneWidget);
  });

  test('cart never mutates the old list', () async {
    SharedPreferences.setMockInitialValues({});
    final cart = CartProvider(await SharedPreferences.getInstance());
    final product = (await fakeService().fetchProducts()).first;

    cart.add(product, '42');
    final before = cart.items;
    cart.add(product, '42');

    expect(identical(before, cart.items), isFalse); // a new list
    expect(before.single.quantity, 1); // old list unchanged
    expect(cart.items.single.quantity, 2);
    expect(() => cart.items.clear(), throwsUnsupportedError);
  });

  group('ProductService errors', () {
    Future<String> errorOf(
      MockClientHandler handler, {
      Duration? timeout,
    }) async {
      final service = ProductService(
        client: MockClient(handler),
        timeout: timeout ?? const Duration(seconds: 10),
      );
      try {
        await service.fetchProducts();
        return 'no error';
      } on ApiException catch (e) {
        return e.message;
      }
    }

    test('no internet', () async {
      final msg = await errorOf(
        (_) => throw http.ClientException('Failed host lookup'),
      );
      expect(msg, contains('No internet'));
    });

    test('socket error', () async {
      final msg = await errorOf(
        (_) => throw const SocketException('Network is unreachable'),
      );
      expect(msg, contains('No internet'));
    });

    test('timeout', () async {
      final msg = await errorOf(
        (_) => Future.delayed(
          const Duration(seconds: 1),
          () => http.Response('[]', 200),
        ),
        timeout: const Duration(milliseconds: 50),
      );
      expect(msg, contains('timed out'));
    });

    test('404', () async {
      expect(
        await errorOf((_) async => http.Response('', 404)),
        contains('404'),
      );
    });

    test('broken JSON', () async {
      final msg = await errorOf((_) async => http.Response('<html>', 200));
      expect(msg, 'Invalid server response.');
    });

    test('wrong JSON shape', () async {
      final msg = await errorOf((_) async => http.Response('{"a":1}', 200));
      expect(msg, 'Invalid server response.');
    });
  });
}
