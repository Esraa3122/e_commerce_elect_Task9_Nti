import 'package:e_commerce_elect/src/core/shopping/shop_product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:e_commerce_elect/src/core/widget/catalog_view.dart';
import 'package:e_commerce_elect/src/feature/details/view/screen/details_screen.dart';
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
                  MaterialPageRoute(
                    builder: (_) => DetailsScreen(
                      product: ShopProduct(
                        id: p.id,
                        name: p.name,
                        image: p.image,
                        price: p.price,
                      ),
                      description: p.description,
                      caption: p.status,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
