import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import '../../core/shopping/shop_product.dart';

class StoreProduct extends ShopProduct {
  StoreProduct.fromJson(Map<String, dynamic> data)
      : category = data['category'] as String,
        brand = data['brand'] as String? ?? '',
        description = data['description'] as String? ?? '',
        rating = data['rating'] as num?,
        available = data['availability'] as bool? ?? true,
        super(
            id: 'bee:${data['product_id']}',
            name: data['name'] as String,
            price: data['price'] as num,
            image: _image(data),
            fromCatalog: true);

  final String category, brand, description;
  final num? rating;
  final bool available;

  static String _image(Map<String, dynamic> data) {
    final url = Uri.tryParse(data['image']?.toString() ?? '');
    if (url != null && url.scheme == 'https' && url.host != 'example.com') {
      return url.toString();
    }
    const pictures = {
      'Smartphone': 'smartphone',
      'Laptop': 'laptop',
      'Wireless Headphones': 'headphones',
      'Smartwatch': 'smartwatch',
      'Professional DSLR Camera': 'camera',
      'Smart TV': 'tv',
      'Tablet': 'tablet',
      'Gaming Console': 'console',
      'Energy-Efficient Refrigerator': 'refrigerator'
    };
    final file = pictures[data['name']];
    return file == null ? '' : 'assets/storefront/$file.webp';
  }
}

typedef CollectionResult = ({List<StoreProduct> products, bool offline});

class StoreCatalog {
  StoreCatalog({Dio? client})
      : _client = client ??
            Dio(BaseOptions(
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8)));
  final Dio _client;
  static const endpoint =
      'https://fake-store-api.mock.beeceptor.com/api/products';

  List<StoreProduct> _parse(dynamic data) => (data as List)
      .cast<Map<String, dynamic>>()
      .map(StoreProduct.fromJson)
      .toList();

  Future<CollectionResult> load() async {
    try {
      final response = await _client.get(endpoint);
      return (products: _parse(response.data), offline: false);
    } on DioException {
      final bundled =
          await rootBundle.loadString('assets/storefront/catalog.json');
      return (products: _parse(jsonDecode(bundled)), offline: true);
    }
  }
}
