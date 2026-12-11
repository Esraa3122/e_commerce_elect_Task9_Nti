import 'package:e_commerce_elect/my_app.dart';
import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'storefront_test.dart' show launch, SampleCatalog;

void main() {
  testWidgets('every catalog card saves to favorites and adds to the bag',
      (tester) async {
    await launch(tester, width: 1024);
    final products = (await SampleCatalog().load()).products;
    for (final product in products) {
      final search = find.byType(TextField);
      await tester.ensureVisible(search);
      await tester.enterText(search, product.name);
      await tester.pumpAndSettle();
      final save = find.byTooltip('Save ${product.name}');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final add = find.byTooltip('Add ${product.name} to bag');
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
    }
    final ids = products.map((p) => p.id);
    expect(Cash.selections.favorites('guest').map((p) => p.id),
        unorderedEquals(ids));
    expect(Cash.selections.bag('guest').map((p) => p.id), unorderedEquals(ids));
  });

  testWidgets(
      'a guest can save, add, restart and remove using the normal screens',
      (tester) async {
    await launch(tester);
    await tester.tap(find.text('Explore headphones'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save Wireless Headphones'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to bag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to bag'));
    await tester.pumpAndSettle();
    expect(Cash.selections.bag('guest').single.quantity, 2);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await Cash.init();
    await tester.pumpWidget(MyApp(catalog: SampleCatalog()));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Wireless Headphones'), findsOneWidget);
    await tester.tap(find.byTooltip('Unsave Wireless Headphones'));
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet'), findsOneWidget);
    await tester.tap(find.text('Bag'));
    await tester.pumpAndSettle();
    expect(find.text('USD 299.98'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove one Wireless Headphones'));
    await tester.pumpAndSettle();
    expect(Cash.selections.bag('guest').single.quantity, 1);
    await tester.tap(find.byTooltip('Remove one Wireless Headphones'));
    await tester.pumpAndSettle();
    expect(find.text('Your bag is empty'), findsOneWidget);
  });
}
