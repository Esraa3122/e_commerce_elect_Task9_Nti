import 'package:e_commerce_elect/src/core/widget/shopping_list_body.dart';
import 'package:e_commerce_elect/src/feature/cart/view/cart_contents.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:e_commerce_elect/src/core/widget/catalog_view.dart';
import 'package:e_commerce_elect/src/feature/cart/cubit/cart_cubit.dart';
import 'package:e_commerce_elect/src/feature/cart/cubit/cart_state.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CartCubit()..addToCartCubit(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Shopping bag')),
        body: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            if (state is CartFailure)
              return StoreMessage(
                icon: Icons.cloud_off,
                title: 'Bag unavailable',
                detail: 'Check your connection and try again.',
                onRetry: context.read<CartCubit>().addToCartCubit,
              );
            if (state is! CartGetSuccess)
              return const Center(child: CircularProgressIndicator());
            return ShoppingListBody(
              unavailable: state.laptopsUnavailable,
              onRetry: context.read<CartCubit>().addToCartCubit,
              child: CartContents(
                lines: state.listscaR,
                onRemove: (product) => context
                    .read<CartCubit>()
                    .removeFromCartCubit(product: product),
              ),
            );
          },
        ),
      ),
    );
  }
}
