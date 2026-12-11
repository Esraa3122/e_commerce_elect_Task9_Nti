import 'package:flutter/material.dart';
import 'package:e_commerce_elect/src/core/widget/catalog_view.dart';
import 'package:e_commerce_elect/src/feature/cart/model/model/model_cart_.dart';

class CartContents extends StatelessWidget {
  const CartContents({super.key, required this.lines, required this.onRemove});
  final List<ModelCaerts> lines;
  final ValueChanged<String> onRemove;
  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty)
      return const StoreMessage(
        icon: Icons.shopping_bag_outlined,
        title: 'Your bag is empty',
        detail: 'Add a laptop to see it here.',
      );
    final subtotal = lines.fold<num>(0, (sum, line) => sum + line.totalPrice);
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
                      'Qty ${line.quantity} × ${line.price.toStringAsFixed(2)}\nLine total: ${line.totalPrice.toStringAsFixed(2)}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      tooltip: 'Remove one from bag',
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => onRemove(line.id),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Subtotal',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  subtotal.toStringAsFixed(2),
                  style: const TextStyle(
                    fontSize: 22,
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
