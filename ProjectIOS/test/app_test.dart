import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:footwear_store/app.dart';
import 'package:footwear_store/screens/cart_screen.dart';
import 'package:footwear_store/screens/checkout_screen.dart';
import 'package:footwear_store/screens/detail_screen.dart';
import 'package:footwear_store/services/product_service.dart';
import 'package:footwear_store/widgets/product_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> shoe(int id, String category, num price) => {
  'id': id,
  'title': 'Shoe $id',
  'brand': 'Brand',
  'category': category,
  'price': price,
  'rating': 4,
  'description': 'Nice shoe',
  'thumbnail': 'https://example.com/$id.png',
  'images': ['https://example.com/$id-1.png', 'https://example.com/$id-2.png'],
  'tags': ['shoes'],
};

ProductService fakeService({bool fail = false}) => ProductService(
  client: MockClient((request) async {
    if (fail) return http.Response('oops', 500);
    final women = request.url.path.contains('womens');
    return http.Response(
      jsonEncode({
        'products': women
            ? [shoe(3, 'womens-shoes', 59.5)]
            : [shoe(1, 'mens-shoes', 100), shoe(2, 'mens-shoes', 80.99)],
      }),
      200,
    );
  }),
);

void main() {
  testWidgets('feed -> detail -> cart -> checkout', (tester) async {
    SharedPreferences.setMockInitialValues({'registration_complete': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(createApp(prefs, service: fakeService()));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsNWidgets(3));
    await tester.tap(find.byType(ProductCard).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('38'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('38'));
    await tester.pump();
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3)); // ждём, пока уйдёт SnackBar
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cart'));
    await tester.pumpAndSettle();
    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.text('\$100.00'), findsNWidgets(2));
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
    await tester.tap(find.byTooltip('Bookmark').first);
    await tester.tap(find.byType(ProductCard).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('40'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('40'));
    await tester.pump();
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3)); // ждём, пока уйдёт SnackBar
    await tester.pumpAndSettle();

    // "убиваем" приложение и запускаем заново с тем же хранилищем
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(createApp(prefs, service: fakeService()));
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget); // бейдж корзины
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

  // Нет RenderFlex overflow ни на маленьком, ни на большом экране:
  // любое переполнение во время теста роняет его с ошибкой.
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

      await tester.ensureVisible(find.byType(ProductCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ProductCard).first);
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
}
