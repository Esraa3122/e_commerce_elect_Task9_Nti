import 'package:e_commerce_elect/src/core/shopping/shop_product.dart';

class ModelFav extends ShopProduct {
  ModelFav({
    super.fromCatalog,
    required super.image,
    required super.price,
    required super.name,
    required super.id,
  });

  factory ModelFav.fromJson(Map<String, dynamic> jsonData) {
    return ModelFav(
      image: jsonData["image"],
      name: jsonData["name"],
      price: jsonData["price"],
      id: jsonData['_id'],
    );
  }
}
