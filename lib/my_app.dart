import 'package:flutter/material.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/store/catalog.dart';
import 'package:e_commerce_elect/src/feature/store/store_screen.dart';
import 'package:e_commerce_elect/src/feature/store/shop_controller.dart';
import 'package:e_commerce_elect/src/feature/store/welcome.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.catalog});
  final StoreCatalog? catalog;
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final controller = ShopController();
  late final catalog = widget.catalog ?? StoreCatalog();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ShopScope(
      controller: controller,
      child: MaterialApp(
          title: 'Circuit',
          debugShowCheckedModeBanner: false,
          theme: storeTheme(),
          builder: (_, child) => Scene(child: child!),
          home: StoreEntry(home: StoreScreen(catalog: catalog))));
}
