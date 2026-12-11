import 'package:flutter/material.dart';

class ShoppingListBody extends StatelessWidget {
  const ShoppingListBody({
    super.key,
    required this.unavailable,
    required this.onRetry,
    required this.child,
  });
  final bool unavailable;
  final VoidCallback onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!unavailable) return child;
    return Column(
      children: [
        ListTile(
          title: const Text('Laptop items could not be loaded.'),
          trailing: TextButton(onPressed: onRetry, child: const Text('Retry')),
        ),
        Expanded(child: child),
      ],
    );
  }
}
