import 'package:flutter/material.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';

enum PriceOrder { featured, ascending, descending }

class CatalogView<T> extends StatefulWidget {
  const CatalogView({
    super.key,
    required this.products,
    required this.name,
    required this.price,
    required this.buildProduct,
  });
  final List<T> products;
  final String Function(T) name;
  final num Function(T) price;
  final Widget Function(T) buildProduct;

  @override
  State<CatalogView<T>> createState() => _CatalogViewState<T>();
}

class _CatalogViewState<T> extends State<CatalogView<T>> {
  final search = TextEditingController();
  String query = '';
  PriceOrder order = PriceOrder.featured;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.products
        .where(
          (p) =>
              widget.name(p).toLowerCase().contains(query.trim().toLowerCase()),
        )
        .toList();
    if (order != PriceOrder.featured) {
      items.sort(
        (a, b) => order == PriceOrder.ascending
            ? widget.price(a).compareTo(widget.price(b))
            : widget.price(b).compareTo(widget.price(a)),
      );
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1024),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: search,
                      onChanged: (value) => setState(() => query = value),
                      decoration: InputDecoration(
                        hintText: 'Search this collection',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: () {
                                  search.clear();
                                  setState(() => query = '');
                                },
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${items.length} ${items.length == 1 ? 'product' : 'products'}',
                          ),
                        ),
                        DropdownButton<PriceOrder>(
                          value: order,
                          onChanged: (value) {
                            if (value != null) setState(() => order = value);
                          },
                          items: const [
                            DropdownMenuItem(
                              value: PriceOrder.featured,
                              child: Text('Featured'),
                            ),
                            DropdownMenuItem(
                              value: PriceOrder.ascending,
                              child: Text('Price: low first'),
                            ),
                            DropdownMenuItem(
                              value: PriceOrder.descending,
                              child: Text('Price: high first'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (items.isEmpty)
              SliverToBoxAdapter(
                child: StoreMessage(
                  icon: Icons.search_off,
                  title: query.trim().isEmpty
                      ? 'No products available'
                      : 'No matching products',
                  detail: query.trim().isEmpty
                      ? 'Check this collection again later.'
                      : 'Try another product name.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final scale =
                        MediaQuery.textScalerOf(context).scale(16) / 16;
                    final width = constraints.crossAxisExtent;
                    final columns = (width / (155 * scale.clamp(1, 2)))
                        .floor()
                        .clamp(1, 4)
                        .toInt();
                    return SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 202 + 76 * scale,
                      ),
                      itemCount: items.length,
                      itemBuilder: (_, index) =>
                          widget.buildProduct(items[index]),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class StoreImage extends StatelessWidget {
  const StoreImage(this.url, {super.key});
  final String url;

  @override
  Widget build(BuildContext context) {
    const placeholder = Center(
      child: Icon(Icons.image_outlined, color: Colors.blueGrey),
    );
    if (url.trim().isEmpty) return placeholder;
    return Image.network(
      url,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (_, error, trace) => placeholder,
    );
  }
}

class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.name,
    required this.image,
    required this.price,
    required this.caption,
    required this.onOpen,
  });
  final String name, image, price, caption;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: StoreImage(image),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Color(0xff475d56)),
              ),
              const SizedBox(height: 3),
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                price,
                style: const TextStyle(
                  color: storeInk,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StoreMessage extends StatelessWidget {
  const StoreMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    this.onRetry,
  });
  final IconData icon;
  final String title, detail;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(detail, textAlign: TextAlign.center),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
