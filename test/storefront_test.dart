import 'package:e_commerce_elect/src/feature/cart/view/cart_contents.dart';
import 'package:e_commerce_elect/src/feature/cart/model/model/model_cart_.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/core/widget/catalog_view.dart';
import 'package:e_commerce_elect/src/feature/home/view/refactors/home_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final width in [320.0, 390.0, 900.0]) {
    testWidgets('department navigation works at width $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 840);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Department? selected;
      var laptopsOpened = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: storeTheme(),
          home: Scaffold(
            body: Storefront(
              onLaptops: () => laptopsOpened = true,
              onDepartment: (d) => selected = d,
              onCart: () {},
              onAccount: () {},
              onFavorites: () {},
            ),
          ),
        ),
      );
      await tester.tap(find.text('Shop laptops'));
      expect(laptopsOpened, isTrue);
      await tester.dragUntilVisible(
        find.text('Women’s clothing').hitTestable(),
        find.byType(ListView),
        const Offset(0, -160),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Women’s clothing'));
      expect(selected, Department.womenswear);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('search, clear and price sort work on the visible collection', (
    tester,
  ) async {
    const items = [
      ('Studio laptop', 900),
      ('Travel laptop', 450),
      ('Desktop', 1200),
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: storeTheme(),
        home: Scaffold(
          body: CatalogView<(String, int)>(
            products: items,
            name: (p) => p.$1,
            price: (p) => p.$2,
            buildProduct: (p) => ProductTile(
              name: p.$1,
              price: p.$2.toString(),
              image: '',
              caption: '',
              onOpen: () {},
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '  LAPTOP ');
    await tester.pump();
    expect(find.text('2 products'), findsOneWidget);
    await tester.tap(find.text('Featured'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price: low first').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<ProductTile>(find.byType(ProductTile))
          .map((p) => p.name),
      ['Travel laptop', 'Studio laptop'],
    );
    await tester.enterText(find.byType(TextField), 'missing');
    await tester.pump();
    expect(find.text('No matching products'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.text('3 products'), findsOneWidget);
  });

  testWidgets('bag shows its empty state and line totals', (tester) async {
    String? removed;
    Future<void> show(List<ModelCaerts> lines) => tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CartContents(
                lines: lines,
                onRemove: (line) => removed = line.id,
              ),
            ),
          ),
        );
    await show([]);
    expect(find.text('Your bag is empty'), findsOneWidget);
    await show([
      ModelCaerts(
        id: 'a',
        name: 'Studio',
        status: '',
        image: '',
        price: 100,
        quantity: 2,
        totalPrice: 200,
      ),
      ModelCaerts(
        id: 'b',
        name: 'Travel',
        status: '',
        image: '',
        price: 50,
        quantity: 1,
        totalPrice: 50,
      ),
    ]);
    expect(find.text('250.00'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove one from bag').first);
    expect(removed, 'a');
  });

  testWidgets(
    'mixed bag preserves both subtotal currencies and removal sources',
    (tester) async {
      final laptop = ModelCaerts(
        id: '1',
        name: 'Laptop',
        status: '',
        image: '',
        price: 200,
        quantity: 1,
        totalPrice: 200,
      );
      final headphones = ModelCaerts(
        id: '1',
        fromCatalog: true,
        name: 'Headphones',
        status: '',
        image: '',
        price: 12.5,
        quantity: 2,
        totalPrice: 25,
      );
      ModelCaerts? removed;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CartContents(
              lines: [laptop, headphones],
              onRemove: (line) => removed = line,
            ),
          ),
        ),
      );
      expect(find.text('200.00'), findsOneWidget);
      expect(find.text('USD 25.00'), findsOneWidget);
      expect(find.text('225.00'), findsNothing);
      await tester.tap(find.byTooltip('Remove one from bag').last);
      expect(removed, same(headphones));
      await tester.tap(find.byTooltip('Remove one from bag').first);
      expect(removed, same(laptop));
    },
  );
}
