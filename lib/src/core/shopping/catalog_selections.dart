import 'dart:convert';
import 'package:e_commerce_elect/src/core/shopping/shop_product.dart';
import 'package:e_commerce_elect/src/feature/cart/model/model/model_cart_.dart';
import 'package:e_commerce_elect/src/feature/fav/model/model_fav.dart';

/// Device-backed selections for the catalog whose IDs are not Elwekala IDs.
class CatalogSelections {
  CatalogSelections(this._read, this._write);
  final String? Function(String) _read;
  final Future<bool> Function(String, String) _write;
  Future<void>? _pending;

  String _key(String owner) => 'catalog.selections.v1.$owner';

  Map<String, dynamic> _entries(String owner) {
    final json = _read(_key(owner));
    return json == null ? {} : jsonDecode(json) as Map<String, dynamic>;
  }

  Future<void> addToBag(String owner, ShopProduct product) =>
      _update(owner, product, quantityChange: 1);
  Future<void> removeOne(String owner, ShopProduct product) =>
      _update(owner, product, quantityChange: -1);
  Future<void> setFavorite(String owner, ShopProduct product, bool saved) =>
      _update(owner, product, favorite: saved);

  Future<void> _update(
    String owner,
    ShopProduct product, {
    int quantityChange = 0,
    bool? favorite,
  }) {
    final operation = (_pending ?? Future<void>.value()).then((_) async {
      final entries = _entries(owner);
      final previous = entries[product.id] as Map<String, dynamic>?;
      final quantity = ((previous?['quantity'] as int? ?? 0) + quantityChange);
      final saved = favorite ?? (previous?['favorite'] as bool? ?? false);
      if (quantity <= 0 && !saved) {
        entries.remove(product.id);
      } else {
        entries[product.id] = {
          'name': product.name,
          'image': product.image,
          'price': product.price,
          'quantity': quantity < 0 ? 0 : quantity,
          'favorite': saved,
        };
      }
      if (!await _write(_key(owner), jsonEncode(entries))) {
        throw StateError('Could not save your selection.');
      }
    });
    final tail = operation.catchError((Object _) {});
    _pending = tail;
    return operation.whenComplete(() {
      if (identical(_pending, tail)) _pending = null;
    });
  }

  List<ModelCaerts> bag(String owner) => [
        for (final entry in _entries(owner).entries)
          if (entry.value['quantity'] > 0)
            ModelCaerts(
              id: entry.key,
              name: entry.value['name'],
              image: entry.value['image'],
              status: '',
              fromCatalog: true,
              price: entry.value['price'],
              quantity: entry.value['quantity'],
              totalPrice: (entry.value['price'] as num) *
                  (entry.value['quantity'] as int),
            ),
      ];

  List<ModelFav> favorites(String owner) => [
        for (final entry in _entries(owner).entries)
          if (entry.value['favorite'] == true)
            ModelFav(
              id: entry.key,
              name: entry.value['name'],
              image: entry.value['image'],
              price: entry.value['price'],
              fromCatalog: true,
            ),
      ];
}
