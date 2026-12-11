class ShopProduct {
  const ShopProduct({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    this.fromCatalog = false,
  });

  final String id, name, image;
  final num price;
  final bool fromCatalog;

  String formatPrice(num amount) =>
      '${fromCatalog ? 'USD ' : ''}${amount.toStringAsFixed(2)}';
}
