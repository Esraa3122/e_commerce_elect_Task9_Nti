import 'package:e_commerce_elect/src/core/widget/shopping_list_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:e_commerce_elect/src/core/widget/catalog_view.dart';
import 'package:e_commerce_elect/src/feature/fav/cubit/fav_cubit.dart';
import 'package:e_commerce_elect/src/feature/fav/cubit/fav_state.dart';

class FavScreen extends StatelessWidget {
  const FavScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FavCubit()..getAllFav(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Favorites')),
        body: BlocBuilder<FavCubit, FavState>(
          builder: (context, state) {
            if (state is FavFailure)
              return StoreMessage(
                icon: Icons.cloud_off,
                title: 'Favorites unavailable',
                detail: 'Check your connection and try again.',
                onRetry: context.read<FavCubit>().getAllFav,
              );
            if (state is! Favget)
              return const Center(child: CircularProgressIndicator());
            if (state.favorites.isEmpty)
              return const StoreMessage(
                icon: Icons.favorite_border,
                title: 'No saved items yet',
                detail: 'Tap the heart on a product to save it here.',
              );
            return ShoppingListBody(
              unavailable: state.laptopsUnavailable,
              onRetry: context.read<FavCubit>().getAllFav,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.favorites.length,
                separatorBuilder: (_, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = state.favorites[index];
                  return Card(
                    color: Colors.white,
                    elevation: 0,
                    child: ListTile(
                      leading: SizedBox(
                        width: 50,
                        height: 50,
                        child: StoreImage(item.image),
                      ),
                      title: Text(item.name),
                      subtitle: Text(item.formatPrice(item.price)),
                      trailing: IconButton(
                        tooltip: 'Remove from favorites',
                        icon: const Icon(Icons.favorite),
                        onPressed: () => context
                            .read<FavCubit>()
                            .removeFromFavCubit(product: item),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
