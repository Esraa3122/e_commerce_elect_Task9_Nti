import 'package:flutter/material.dart';
import '../../core/style/store_theme.dart';
import '../../core/widget/shopper_access.dart';
import '../profile/view/screen/profile_screen.dart';
import 'catalog.dart';
import 'detail_page.dart';
import 'selection_page.dart';
import 'shop_controller.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, required this.catalog});
  final StoreCatalog catalog;
  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  int tab = 0;
  late Future<CollectionResult> collection = widget.catalog.load();
  final search = TextEditingController();
  String category = 'All';
  String sort = 'Featured';
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void choose(int i) async {
    if (i != 3) {
      setState(() => tab = i);
      return;
    }
    if (!await ensureShopper(context) || !mounted) return;
    ShopScope.of(context).reloadAccount();
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
    if (mounted) ShopScope.of(context).reloadAccount();
  }

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    return Scaffold(
        body: SafeArea(
            bottom: false,
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1160),
                    child: Column(children: [
                      Padding(
                          padding: const EdgeInsets.fromLTRB(18, 10, 14, 8),
                          child: Row(children: [
                            const Expanded(child: Wordmark(size: 36)),
                            IconButton(
                                tooltip: 'Account',
                                onPressed: () => choose(3),
                                icon:
                                    const Icon(Icons.account_circle_outlined)),
                          ])),
                      Expanded(
                          child: AnimatedSwitcher(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 200),
                              child: tab == 0
                                  ? FutureBuilder<CollectionResult>(
                                      key: const ValueKey('shop'),
                                      future: collection,
                                      builder: (context, snap) {
                                        if (snap.hasError) {
                                          return Center(
                                              child: Glass(
                                                  padding:
                                                      const EdgeInsets.all(20),
                                                  child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        const Text(
                                                            'The collection could not be loaded.'),
                                                        TextButton(
                                                            onPressed: () =>
                                                                setState(() =>
                                                                    collection = widget
                                                                        .catalog
                                                                        .load()),
                                                            child: const Text(
                                                                'Try again'))
                                                      ])));
                                        }
                                        if (!snap.hasData) {
                                          return const Center(
                                              child:
                                                  CircularProgressIndicator());
                                        }
                                        return catalogView(snap.data!);
                                      })
                                  : SelectionPage(
                                      key: ValueKey(tab),
                                      bag: tab == 2,
                                      onBrowse: () => choose(0)))),
                    ])))),
        bottomNavigationBar: SafeArea(
            top: false,
            child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 610),
                    child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
                        child: Glass(
                            radius: 24,
                            child: NavigationBar(
                                backgroundColor: Colors.transparent,
                                indicatorColor: const Color(0x55c2a1f0),
                                height: 62,
                                selectedIndex: tab,
                                onDestinationSelected: choose,
                                destinations: [
                                  const NavigationDestination(
                                      icon: Icon(Icons.grid_view_rounded),
                                      label: 'Shop'),
                                  const NavigationDestination(
                                      icon: Icon(Icons.favorite_border_rounded),
                                      selectedIcon: Icon(Icons.favorite),
                                      label: 'Favorites'),
                                  NavigationDestination(
                                      icon: Badge(
                                          isLabelVisible: shop.count > 0,
                                          label: Text('${shop.count}'),
                                          child: const Icon(
                                              Icons.shopping_bag_outlined)),
                                      label: 'Bag'),
                                ])))))));
  }

  Widget catalogView(CollectionResult data) {
    final all = data.products;
    final categories = {'All', ...all.map((p) => p.category)};
    final q = search.text.trim().toLowerCase();
    final items = all
        .where((p) =>
            (category == 'All' || p.category == category) &&
            ('${p.name} ${p.brand}'.toLowerCase().contains(q)))
        .toList();
    if (sort != 'Featured') {
      items.sort((a, b) => sort == 'Price: low first'
          ? a.price.compareTo(b.price)
          : b.price.compareTo(a.price));
    }
    final hero = all.where((p) => p.name == 'Wireless Headphones').firstOrNull;
    return CustomScrollView(
        key: const PageStorageKey('catalog-scroll'),
        slivers: [
          SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              sliver: SliverToBoxAdapter(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                    if (hero != null && q.isEmpty) ...[
                      ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(children: [
                            Positioned.fill(
                                child: Image.asset(heroImage,
                                    fit: BoxFit.cover,
                                    alignment: const Alignment(.25, 0))),
                            const Positioned.fill(
                                child: DecoratedBox(
                                    decoration: BoxDecoration(
                                        gradient: LinearGradient(colors: [
                              Color(0xb521152c),
                              Color(0x00181022)
                            ])))),
                            Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(21, 27, 18, 24),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(hero.brand.toUpperCase(),
                                          style: const TextStyle(
                                              letterSpacing: 2,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: peach)),
                                      const SizedBox(height: 10),
                                      const Text('Wireless\nheadphones',
                                          style: TextStyle(
                                              fontSize: 34,
                                              height: 1.02,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: -1.7)),
                                      const SizedBox(height: 14),
                                      FilledButton.tonal(
                                          onPressed: () => open(hero),
                                          child:
                                              const Text('Explore headphones')),
                                    ]))
                          ])),
                      const SizedBox(height: 18)
                    ],
                    TextField(
                        controller: search,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: 'Search products or brands',
                            suffixIcon: q.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    onPressed: () {
                                      search.clear();
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.close)))),
                    if (data.offline)
                      Row(children: [
                        const Expanded(
                            child: Text('Showing the saved catalog',
                                style: TextStyle(color: mist))),
                        TextButton(
                            onPressed: () => setState(
                                () => collection = widget.catalog.load()),
                            child: const Text('Retry'))
                      ]),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          for (final name in categories)
                            Padding(
                                padding: const EdgeInsets.only(right: 7),
                                child: ChoiceChip(
                                    label: Text(name),
                                    selected: category == name,
                                    showCheckmark: false,
                                    selectedColor: lilac,
                                    labelStyle: TextStyle(
                                        color: category == name
                                            ? ink
                                            : Colors.white),
                                    backgroundColor: const Color(0x553e3349),
                                    onSelected: (_) =>
                                        setState(() => category = name))),
                        ])),
                    const SizedBox(height: 10),
                    Row(children: [
                      const Expanded(
                          child: Text('The collection',
                              style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -.8))),
                      PopupMenuButton<String>(
                          tooltip: 'Sort products',
                          icon: const Icon(Icons.tune),
                          initialValue: sort,
                          onSelected: (v) => setState(() => sort = v),
                          itemBuilder: (_) => [
                                for (final v in [
                                  'Featured',
                                  'Price: low first',
                                  'Price: high first'
                                ])
                                  PopupMenuItem(value: v, child: Text(v))
                              ])
                    ]),
                  ]))),
          if (items.isEmpty)
            const SliverToBoxAdapter(
                child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('No matching products')))),
          SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              sliver: SliverLayoutBuilder(builder: (context, c) {
                final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                final cols = (c.crossAxisExtent / (151 * scale.clamp(1, 2)))
                    .floor()
                    .clamp(1, 4)
                    .toInt();
                final width = (c.crossAxisExtent - (cols - 1) * 12) / cols;
                return SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: width * .86 + 110 * scale),
                    itemCount: items.length,
                    itemBuilder: (_, i) => _ProductCard(
                        product: items[i], onOpen: () => open(items[i])));
              })),
        ]);
  }

  void open(StoreProduct p) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => ProductDetails(p)));
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onOpen});
  final StoreProduct product;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    final p = product;
    final shop = ShopScope.of(context);
    return Glass(
        radius: 18,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
              child: Stack(fit: StackFit.expand, children: [
            InkWell(
                onTap: onOpen,
                child: Semantics(
                    button: true,
                    label: 'View ${p.name}',
                    child: Hero(tag: p.id, child: ProductImage(p.image)))),
            Positioned(top: 4, right: 4, child: SaveButton(p)),
          ])),
          Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 6),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.brand,
                        style: const TextStyle(fontSize: 11, color: mist)),
                    InkWell(
                        onTap: onOpen,
                        child: Text(p.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15))),
                    Row(children: [
                      Expanded(
                          child: Text(p.formatPrice(p.price),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, color: peach))),
                      IconButton(
                          tooltip: 'Add ${p.name} to bag',
                          visualDensity: VisualDensity.compact,
                          onPressed: !p.available || shop.busy('add/${p.id}')
                              ? null
                              : () => shop.change(context, p, 'add'),
                          icon: const Icon(Icons.add_shopping_cart_outlined,
                              size: 19))
                    ])
                  ]))
        ]));
  }
}
