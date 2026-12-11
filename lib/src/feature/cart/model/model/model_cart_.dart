import 'package:e_commerce_elect/src/core/shopping/shop_product.dart';

class ModelCaerts extends ShopProduct {
  final num quantity;
  final num totalPrice;
  final String status;

  ModelCaerts({
    super.fromCatalog,
    required super.id,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    required super.image,
    required super.name,
    required super.price,
  });
  factory ModelCaerts.fromJson(Map<String, dynamic> jsonData) {
    return ModelCaerts(
      id: jsonData['_id'],
      quantity: jsonData["quantity"],
      totalPrice: jsonData["totalPrice"],
      status: jsonData["status"],
      image: jsonData["image"],
      name: jsonData["name"],
      price: jsonData["price"],
    );
  }
}
