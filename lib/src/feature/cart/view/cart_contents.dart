import 'package:flutter/material.dart';
import 'package:e_commerce_elect/src/core/widget/catalog_view.dart';
import 'package:e_commerce_elect/src/feature/cart/model/model/model_cart_.dart';

class CartContents extends StatelessWidget {
  const CartContents({super.key, required this.lines, required this.onRemove});
  final List<ModelCaerts> lines;
  final ValueChanged<ModelCaerts> onRemove;
  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty)
      return const StoreMessage(
        icon: Icons.shopping_bag_outlined,
        title: 'Your bag is empty',
        detail: 'Add a product to see it here.',
      );
    final subtotals = <bool, num>{};
    for (final line in lines) {
      subtotals.update(
        line.fromCatalog,
        (sum) => sum + line.totalPrice,
        ifAbsent: () => line.totalPrice,
      );
    }
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: lines.length,
              separatorBuilder: (_, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final line = lines[index];
                return Card(
                  color: Colors.white,
                  elevation: 0,
                  child: ListTile(
                    leading: SizedBox(
                      width: 50,
                      height: 50,
                      child: StoreImage(line.image),
                    ),
                    title: Text(line.name),
                    subtitle: Text(
                      'Qty ${line.quantity} × ${line.formatPrice(line.price)}\nLine total: ${line.formatPrice(line.totalPrice)}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      tooltip: 'Remove one from bag',
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => onRemove(line),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          for (final entry in subtotals.entries)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      subtotals.length == 1
                          ? 'Subtotal'
                          : entry.key
                              ? 'Catalog subtotal'
                              : 'Laptops subtotal',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${entry.key ? "USD " : ""}${entry.value.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
