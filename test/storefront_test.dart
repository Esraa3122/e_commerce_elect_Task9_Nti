import 'dart:convert';
import 'dart:io';

import 'package:e_commerce_elect/my_app.dart';
import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/feature/store/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SampleCatalog extends StoreCatalog {
  @override
  Future<CollectionResult> load() async {
    final rows =
        jsonDecode(File('assets/storefront/catalog.json').readAsStringSync())
            as List;
    return (
      products:
          rows.cast<Map<String, dynamic>>().map(StoreProduct.fromJson).toList(),
      offline: false
    );
  }
}

Future<void> launch(WidgetTester tester,
    {bool welcomed = true, double width = 390}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 844);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({'circuit.welcomed': welcomed});
  await Cash.init();
  await tester.pumpWidget(MyApp(catalog: SampleCatalog()));
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first launch shows onboarding and remembers completion',
      (tester) async {
    await launch(tester, welcomed: false);
    expect(find.text('Discover your next device'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Keep your favorites'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start shopping'));
    await tester.pumpAndSettle();
    expect(Cash.welcomed, isTrue);
    expect(find.text('The collection'), findsOneWidget);
  });
  for (final width in [320.0, 1024.0]) {
    testWidgets('search and category filter work at width $width',
        (tester) async {
      await launch(tester, width: width);
      await tester.enterText(find.byType(TextField), 'camera');
      await tester.pumpAndSettle();
      expect(find.text('Professional DSLR Camera'), findsOneWidget);
      await tester.tap(find.text('Electronics'));
      await tester.pumpAndSettle();
      expect(find.text('No matching products'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('account form validates input and switches to registration',
      (tester) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    await tester.tap(find.text('New to Circuit? Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('National ID'), findsOneWidget);
  });
}
