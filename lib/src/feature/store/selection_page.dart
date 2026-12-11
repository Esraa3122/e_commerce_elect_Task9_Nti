import 'package:flutter/material.dart';
import '../../core/style/store_theme.dart';
import '../../core/shopping/shop_product.dart';
import 'shop_controller.dart';

class SelectionPage extends StatelessWidget {
  const SelectionPage({super.key, required this.bag, required this.onBrowse});
  final bool bag;
  final VoidCallback onBrowse;
  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final lines = shop.bag;
    final List<ShopProduct> items = bag ? lines : shop.favorites;
    final total = lines.fold<num>(0, (sum, p) => sum + p.totalPrice);
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(bag ? 'Shopping bag' : 'Favorites',
                  style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1))),
          if (items.isEmpty)
            Expanded(
                child: Center(
                    child: Glass(
                        padding: const EdgeInsets.all(26),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(
                              bag
                                  ? Icons.shopping_bag_outlined
                                  : Icons.favorite_border,
                              size: 40,
                              color: lilac),
                          const SizedBox(height: 14),
                          Text(bag ? 'Your bag is empty' : 'No favorites yet',
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 16),
                          FilledButton(
                              onPressed: onBrowse,
                              child: const Text('Browse products'))
                        ]))))
          else
            Expanded(
                child: ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, i) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final p = items[i];
                      return Glass(
                          padding: const EdgeInsets.all(12),
                          child: Row(children: [
                            ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox.square(
                                    dimension: 58,
                                    child: ProductImage(p.image))),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(p.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  Text(p.formatPrice(p.price),
                                      style: const TextStyle(color: mist)),
                                  if (bag)
                                    Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          IconButton(
                                              tooltip: 'Remove one ${p.name}',
                                              onPressed:
                                                  shop.busy('remove/${p.id}')
                                                      ? null
                                                      : () => shop.change(
                                                          context, p, 'remove'),
                                              icon: const Icon(
                                                  Icons.remove_circle_outline)),
                                          Text('${lines[i].quantity}'),
                                          IconButton(
                                              tooltip: 'Add one ${p.name}',
                                              onPressed:
                                                  shop.busy('add/${p.id}')
                                                      ? null
                                                      : () => shop.change(
                                                          context, p, 'add'),
                                              icon: const Icon(
                                                  Icons.add_circle_outline)),
                                        ])
                                ])),
                            if (!bag)
                              IconButton(
                                  tooltip: 'Unsave ${p.name}',
                                  onPressed: shop.busy('save/${p.id}')
                                      ? null
                                      : () => shop.change(context, p, 'save'),
                                  icon:
                                      const Icon(Icons.favorite, color: peach)),
                          ]));
                    })),
          if (bag && items.isNotEmpty)
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Glass(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      const Expanded(
                          child:
                              Text('Subtotal', style: TextStyle(fontSize: 17))),
                      Text('USD ${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800))
                    ]))),
        ]));
  }
}
