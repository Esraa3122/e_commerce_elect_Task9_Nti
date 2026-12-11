import 'package:e_commerce_elect/src/core/shopping/catalog_selections.dart';
import 'package:e_commerce_elect/src/core/shopping/shop_product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const product = ShopProduct(
    id: '1',
    name: 'Headphones',
    image: '',
    price: 12.50,
    fromCatalog: true,
  );
  late Map<String, String> disk;
  CatalogSelections openStore() =>
      CatalogSelections((key) => disk[key], (key, value) async {
        await Future<void>.delayed(Duration.zero);
        disk[key] = value;
        return true;
      });
  setUp(() => disk = {});

  test(
    'rapid adds and repeated favorites survive restart and stay account-specific',
    () async {
      final store = openStore();
      await Future.wait([
        store.addToBag('alice', product),
        store.addToBag('alice', product),
        store.setFavorite('alice', product, true),
        store.setFavorite('alice', product, true),
      ]);
      final restored = openStore();
      expect(restored.bag('alice').single.totalPrice, 25);
      expect(restored.bag('alice').single.quantity, 2);
      expect(restored.favorites('alice').single.name, 'Headphones');
      expect(restored.favorites('bob'), isEmpty);
      expect(restored.bag('bob'), isEmpty);

      await restored.removeOne('alice', product);
      expect(restored.bag('alice').single.quantity, 1);
      await restored.removeOne('alice', product);
      expect(restored.bag('alice'), isEmpty);
      expect(restored.favorites('alice'), hasLength(1));
      await restored.setFavorite('alice', product, false);
      expect(openStore().favorites('alice'), isEmpty);
    },
  );

  test('a failed write does not block the next operation', () async {
    var fail = true;
    final store = CatalogSelections((key) => disk[key], (key, value) async {
      if (fail) return false;
      disk[key] = value;
      return true;
    });
    await expectLater(store.addToBag('alice', product), throwsStateError);
    fail = false;
    await store.addToBag('alice', product);
    expect(store.bag('alice').single.quantity, 1);
  });
}
