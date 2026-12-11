import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:e_commerce_elect/src/core/widget/catalog_view.dart';
import 'package:e_commerce_elect/src/core/widget/shopper_access.dart';
import 'package:e_commerce_elect/src/feature/cart/cubit/cart_cubit.dart';
import 'package:e_commerce_elect/src/feature/cart/cubit/cart_state.dart';
import 'package:e_commerce_elect/src/feature/cart/view/screen/cart_screen.dart';
import 'package:e_commerce_elect/src/feature/fav/cubit/fav_cubit.dart';
import 'package:e_commerce_elect/src/feature/fav/cubit/fav_state.dart';
import 'package:e_commerce_elect/src/core/shopping/shop_product.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({
    super.key,
    required this.product,
    required this.description,
    required this.caption,
  });
  final ShopProduct product;
  final String description, caption;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product details'),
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
        price: product.formatPrice(product.price),
        description: description,
        caption: caption,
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
                                  product: product,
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
                                    product: product,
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

class ProductDetails extends StatelessWidget {
  const ProductDetails({
    super.key,
    required this.name,
    required this.image,
    required this.description,
    required this.price,
    required this.caption,
  });
  final String name, image, description, price, caption;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Container(
              height: 250,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: StoreImage(image),
            ),
            const SizedBox(height: 22),
            Text(caption),
            const SizedBox(height: 6),
            Text(
              name,
              style: const TextStyle(
                fontSize: 26,
                height: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              price,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            if (description.trim().isNotEmpty) ...[
              const Divider(height: 32),
              Text(
                'Description',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(description, style: const TextStyle(height: 1.5)),
            ],
          ],
        ),
      ),
    );
  }
}
