import 'package:flutter/material.dart';
import '../../core/style/store_theme.dart';
import 'catalog.dart';
import 'shop_controller.dart';

class SaveButton extends StatelessWidget {
  const SaveButton(this.product, {super.key});
  final StoreProduct product;
  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final saved = shop.saved(product.id);
    return IconButton.filled(
        tooltip: (saved ? 'Unsave ' : 'Save ') + product.name,
        style: IconButton.styleFrom(
            backgroundColor: const Color(0xca211a2d),
            foregroundColor: saved ? peach : Colors.white),
        onPressed: shop.busy('save/${product.id}')
            ? null
            : () => shop.change(context, product, 'save'),
        icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 170),
            child: Icon(saved ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(saved), size: 19)));
  }
}

class ProductDetails extends StatelessWidget {
  const ProductDetails(this.product, {super.key});
  final StoreProduct product;
  @override
  Widget build(BuildContext context) {
    final p = product;
    final shop = ShopScope.of(context);
    return Scaffold(
        appBar: AppBar(
            title: Text(p.category),
            actions: [SaveButton(p), const SizedBox(width: 8)]),
        body: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(padding: const EdgeInsets.all(18), children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: AspectRatio(
                          aspectRatio: 1.55,
                          child:
                              Hero(tag: p.id, child: ProductImage(p.image)))),
                  const SizedBox(height: 16),
                  Reveal(
                      child: Glass(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.brand,
                                    style: const TextStyle(color: peach)),
                                Text(p.name,
                                    style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -1.3)),
                                if (p.rating != null)
                                  Text('★ ${p.rating}',
                                      style: const TextStyle(color: lilac)),
                                const SizedBox(height: 15),
                                Text(p.description,
                                    style: const TextStyle(
                                        fontSize: 16, height: 1.5)),
                                const Divider(height: 32),
                                Text(p.formatPrice(p.price),
                                    style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 16),
                                FilledButton.icon(
                                    onPressed: !p.available ||
                                            shop.busy('add/${p.id}')
                                        ? null
                                        : () => shop.change(context, p, 'add'),
                                    icon:
                                        const Icon(Icons.shopping_bag_outlined),
                                    label: Text(p.available
                                        ? 'Add to bag'
                                        : 'Out of stock')),
                              ])))
                ]))));
  }
}
