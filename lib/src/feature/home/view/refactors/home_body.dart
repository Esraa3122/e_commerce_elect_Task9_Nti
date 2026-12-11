import 'package:flutter/material.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';

enum Department {
  electronics(
    'Electronics',
    'electronics',
    Icons.headphones_outlined,
    Color(0xffdae9ed),
  ),
  jewelry('Jewelry', 'jewelery', Icons.diamond_outlined, Color(0xfff4e2d8)),
  menswear(
    "Men’s clothing",
    "men's%20clothing",
    Icons.checkroom,
    Color(0xffe3e4ef),
  ),
  womenswear(
    "Women’s clothing",
    "women's%20clothing",
    Icons.shopping_bag_outlined,
    Color(0xffe8ebd4),
  );

  const Department(this.label, this.endpoint, this.icon, this.color);
  final String label;
  final String endpoint;
  final IconData icon;
  final Color color;
}

class Storefront extends StatelessWidget {
  const Storefront({
    super.key,
    required this.onLaptops,
    required this.onDepartment,
    required this.onCart,
    required this.onFavorites,
    required this.onAccount,
  });
  final VoidCallback onLaptops, onCart, onFavorites, onAccount;
  final ValueChanged<Department> onDepartment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 940),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: storeInk,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.bolt_rounded, color: storeAccent),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Circuit',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Favorites',
                  onPressed: onFavorites,
                  icon: const Icon(Icons.favorite_border),
                ),
                IconButton(
                  tooltip: 'Shopping bag',
                  onPressed: onCart,
                  icon: const Icon(Icons.shopping_bag_outlined),
                ),
                IconButton(
                  tooltip: 'Account',
                  onPressed: onAccount,
                  icon: const Icon(Icons.account_circle_outlined),
                ),
              ],
            ),
            const SizedBox(height: 28),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ColoredBox(
                color: storeInk,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 320),
                      child: AspectRatio(
                        aspectRatio: 1.9,
                        child: Image.asset(
                          'assets/storefront/laptops.webp',
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'The laptop edit',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.05,
                                letterSpacing: -1.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          FilledButton(
                            onPressed: onLaptops,
                            style: FilledButton.styleFrom(
                              backgroundColor: storeAccent,
                              foregroundColor: storeInk,
                            ),
                            child: const Text('Shop laptops'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Shop by category',
              style: TextStyle(
                fontSize: 23,
                letterSpacing: -.8,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 720
                    ? 4
                    : constraints.maxWidth < 280
                    ? 1
                    : 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final department in Department.values)
                      SizedBox(
                        width:
                            (constraints.maxWidth - 12 * (columns - 1)) /
                            columns,
                        child: Material(
                          color: department.color,
                          borderRadius: BorderRadius.circular(18),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => onDepartment(department),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Icon(
                                        department.icon,
                                        size: 30,
                                        color: storeInk,
                                      ),
                                      const Icon(
                                        Icons.north_east,
                                        size: 15,
                                        color: storeInk,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    department.label,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
