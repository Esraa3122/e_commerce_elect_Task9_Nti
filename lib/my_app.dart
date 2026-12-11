import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/cart/cubit/cart_cubit.dart';
import 'package:e_commerce_elect/src/feature/fav/cubit/fav_cubit.dart';
import 'package:e_commerce_elect/src/feature/home/view/screen/home_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CartCubit()),
        BlocProvider(create: (_) => FavCubit()),
      ],
      child: MaterialApp(
        title: 'Circuit Store',
        theme: storeTheme(),
        debugShowCheckedModeBanner: false,
        home: const StoreHomeScreen(),
      ),
    );
  }
}
