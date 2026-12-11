import 'package:flutter/material.dart';
import 'package:e_commerce_elect/src/core/widget/shopper_access.dart';
import 'package:e_commerce_elect/src/feature/cart/view/screen/cart_screen.dart';
import 'package:e_commerce_elect/src/feature/fav/view/screen.dart';
import 'package:e_commerce_elect/src/feature/home/view/refactors/home_body.dart';
import 'package:e_commerce_elect/src/feature/laps/view/screen/home_lab_cat.dart';
import 'package:e_commerce_elect/src/feature/products/view/screen/electronics_screen.dart';
import 'package:e_commerce_elect/src/feature/profile/view/screen/profile_screen.dart';

class StoreHomeScreen extends StatelessWidget {
  const StoreHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Future<void> open(Widget screen, {bool personal = false}) async {
      if (personal && !await ensureShopper(context)) return;
      if (!context.mounted) return;
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => screen));
    }

    return Scaffold(
      body: SafeArea(
        child: Storefront(
          onLaptops: () => open(const HomeLabCat()),
          onDepartment: (department) => open(
            ElectronicsScreen(
              endpoint: department.endpoint,
              title: department.label,
            ),
          ),
          onCart: () => open(const CartScreen(), personal: true),
          onFavorites: () => open(const FavScreen(), personal: true),
          onAccount: () => open(const ProfileScreen(), personal: true),
        ),
      ),
    );
  }
}
