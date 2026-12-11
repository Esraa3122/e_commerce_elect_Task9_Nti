import 'package:flutter/material.dart';
import 'package:e_commerce_elect/src/core/widget/catalog_view.dart';
import 'package:e_commerce_elect/src/feature/home/model/model/home_modle.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.modelElectronics});
  final ModelElectronics modelElectronics;

  @override
  Widget build(BuildContext context) {
    final product = modelElectronics;
    return Scaffold(
      appBar: AppBar(title: const Text('Product details')),
      body: ProductDetails(
        name: product.title,
        image: product.image,
        description: product.description,
        price: 'USD ${product.price.toStringAsFixed(2)}',
        caption: '★ ${product.rating.rate} · ${product.rating.count} reviews',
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
