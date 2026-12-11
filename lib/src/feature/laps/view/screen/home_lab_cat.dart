import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:e_commerce_elect/src/core/widget/catalog_view.dart';
import 'package:e_commerce_elect/src/core/widget/shopper_access.dart';
import 'package:e_commerce_elect/src/feature/cart/cubit/cart_cubit.dart';
import 'package:e_commerce_elect/src/feature/cart/cubit/cart_state.dart';
import 'package:e_commerce_elect/src/feature/cart/view/screen/cart_screen.dart';
import 'package:e_commerce_elect/src/feature/details/view/screen/details_screen.dart';
import 'package:e_commerce_elect/src/feature/fav/cubit/fav_cubit.dart';
import 'package:e_commerce_elect/src/feature/fav/cubit/fav_state.dart';
import 'package:e_commerce_elect/src/feature/laps/cubit/home_lap_cubit.dart';
import 'package:e_commerce_elect/src/feature/laps/cubit/home_lap_state.dart';
import 'package:e_commerce_elect/src/feature/laps/model/model.dart';

class HomeLabCat extends StatelessWidget {
  const HomeLabCat({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeLapCubit()..getAllLapCubit(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Laptops')),
        body: BlocBuilder<HomeLapCubit, HomeLapState>(
          builder: (context, state) {
            if (state is HomeLapFailure)
              return StoreMessage(
                icon: Icons.cloud_off,
                title: 'Collection unavailable',
                detail: 'Check your connection and try again.',
                onRetry: context.read<HomeLapCubit>().getAllLapCubit,
              );
            if (state is! HomeLapSucces)
              return const Center(child: CircularProgressIndicator());
            return CatalogView<ModelLapCategory>(
              products: state.listLap,
              name: (p) => p.name,
              price: (p) => p.price,
              buildProduct: (p) => ProductTile(
                name: p.name,
                image: p.image,
                caption: p.status,
                price: p.price.toStringAsFixed(2),
                onOpen: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => _LaptopDetails(product: p)),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LaptopDetails extends StatelessWidget {
  const _LaptopDetails({required this.product});
  final ModelLapCategory product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laptop details'),
        actions: [
          IconButton(
            tooltip: 'Shopping bag',
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () async {
              if (await ensureShopper(context) && context.mounted) {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: ProductDetails(
        name: product.name,
        image: product.image,
        price: product.price.toStringAsFixed(2),
        description: product.description,
        caption: product.status,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              BlocConsumer<FavCubit, FavState>(
                listener: (context, state) {
                  if (state is FavSuccess || state is FavFailure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state is FavSuccess
                              ? 'Added to favorites.'
                              : 'Could not save this item. Try again.',
                        ),
                      ),
                    );
                  }
                },
                builder: (context, state) => IconButton.outlined(
                  tooltip: 'Add to favorites',
                  icon: const Icon(Icons.favorite_border),
                  onPressed: state is FavLoading
                      ? null
                      : () async {
                          if (await ensureShopper(context) && context.mounted)
                            await context.read<FavCubit>().addFavCubit(
                              productId: product.id,
                            );
                        },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BlocConsumer<CartCubit, CartState>(
                  listener: (context, state) {
                    if (state is CartSuccess || state is CartFailure) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            state is CartSuccess
                                ? 'Added to your bag.'
                                : 'Could not add this item. Try again.',
                          ),
                        ),
                      );
                    }
                  },
                  builder: (context, state) => FilledButton.icon(
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: Text(
                      state is CartLoading ? 'Adding…' : 'Add to bag',
                    ),
                    onPressed: state is CartLoading
                        ? null
                        : () async {
                            if (await ensureShopper(context) && context.mounted)
                              await context.read<CartCubit>().addCartCubit(
                                productId: product.id,
                              );
                          },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
