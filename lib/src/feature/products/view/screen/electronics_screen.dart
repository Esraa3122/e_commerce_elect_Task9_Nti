import 'package:e_commerce_elect/src/core/shopping/shop_product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:e_commerce_elect/src/core/widget/catalog_view.dart';
import 'package:e_commerce_elect/src/feature/home/cubit/home_cubit.dart';
import 'package:e_commerce_elect/src/feature/home/cubit/home_state.dart';
import 'package:e_commerce_elect/src/feature/home/model/data/data_post.dart';
import 'package:e_commerce_elect/src/feature/home/model/model/home_modle.dart';
import 'package:e_commerce_elect/src/feature/details/view/screen/details_screen.dart';

class ElectronicsScreen extends StatelessWidget {
  const ElectronicsScreen({
    super.key,
    required this.endpoint,
    required this.title,
  });
  final String endpoint, title;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ElectronicsCubit(DataElectronics())
        ..getDataElectronicsCubit(endPoint: endpoint),
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: BlocBuilder<ElectronicsCubit, ElectronicsState>(
          builder: (context, state) {
            if (state is ElectronicsFailure)
              return StoreMessage(
                icon: Icons.cloud_off,
                title: 'Collection unavailable',
                detail: state.errorMessage,
                onRetry: () => context
                    .read<ElectronicsCubit>()
                    .getDataElectronicsCubit(endPoint: endpoint),
              );
            if (state is! ElectronicsSuccess)
              return const Center(child: CircularProgressIndicator());
            return CatalogView<ModelElectronics>(
              products: state.getdataElectronics,
              name: (p) => p.title,
              price: (p) => p.price,
              buildProduct: (p) => ProductTile(
                name: p.title,
                image: p.image,
                price: 'USD ${p.price.toStringAsFixed(2)}',
                caption: '★ ${p.rating.rate} · ${p.rating.count} reviews',
                onOpen: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailsScreen(
                      product: ShopProduct(
                        id: p.id.toString(),
                        name: p.title,
                        image: p.image,
                        price: p.price,
                        fromCatalog: true,
                      ),
                      description: p.description,
                      caption: '★ ${p.rating.rate} · ${p.rating.count} reviews',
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
