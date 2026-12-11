import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/core/shopping/shop_product.dart';
import 'package:e_commerce_elect/src/feature/cart/cubit/cart_cubit.dart';
import 'package:e_commerce_elect/src/feature/cart/cubit/cart_state.dart';
import 'package:e_commerce_elect/src/feature/cart/model/data/data_cart_.dart';
import 'package:e_commerce_elect/src/feature/cart/model/model/model_cart_.dart';
import 'package:e_commerce_elect/src/feature/details/view/screen/details_screen.dart';
import 'package:e_commerce_elect/src/feature/fav/cubit/fav_cubit.dart';
import 'package:e_commerce_elect/src/feature/fav/cubit/fav_state.dart';
import 'package:e_commerce_elect/src/feature/fav/data/data_fav.dart';
import 'package:e_commerce_elect/src/feature/fav/model/model_fav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CartRemote extends DataCart {
  final added = <String>[];
  final removed = <String>[];
  bool offline = false;

  @override
  Future<void> add(String id) async {
    added.add(id);
  }

  @override
  Future<void> remove(String id) async {
    removed.add(id);
  }

  @override
  Future<List<ModelCaerts>> getAll() async {
    if (offline) throw Exception('offline');
    return [
      ModelCaerts(
          id: '1',
          quantity: 1,
          totalPrice: 200,
          status: '',
          image: '',
          name: 'Laptop',
          price: 200)
    ];
  }
}

class _FavoritesRemote extends FavData {
  final added = <String>[];
  final removed = <String>[];
  @override
  Future<void> add(String id) async {
    added.add(id);
  }

  @override
  Future<void> remove(String id) async {
    removed.add(id);
  }

  @override
  Future<List<ModelFav>> getAll() async =>
      [ModelFav(id: '1', image: '', price: 200, name: 'Laptop')];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const catalog = ShopProduct(
      id: '1', name: 'Ring', image: '', price: 19, fromCatalog: true);
  const laptop = ShopProduct(id: '1', name: 'Laptop', image: '', price: 200);
  late _CartRemote remoteCart;
  late _FavoritesRemote remoteFavorites;
  late CartCubit cart;
  late FavCubit favorites;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Cash.init();
    await Cash.saveSession('test-token', 'shopper-a');
    remoteCart = _CartRemote();
    remoteFavorites = _FavoritesRemote();
    cart = CartCubit(cart: remoteCart);
    favorites = FavCubit(favData: remoteFavorites);
  });

  tearDown(() async {
    await cart.close();
    await favorites.close();
  });

  testWidgets('both actions on a catalog detail save to the signed-in account',
      (tester) async {
    await tester.pumpWidget(MultiBlocProvider(
        providers: [
          BlocProvider<CartCubit>.value(value: cart),
          BlocProvider<FavCubit>.value(value: favorites),
        ],
        child: const MaterialApp(
            home: DetailsScreen(
                product: catalog, description: '', caption: 'Jewelry'))));
    await tester.tap(find.text('Add to bag'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to favorites'));
    await tester.pumpAndSettle();
    expect(Cash.selections.bag('shopper-a').single.name, 'Ring');
    expect(Cash.selections.favorites('shopper-a').single.name, 'Ring');
    expect(remoteCart.added, isEmpty);
    expect(remoteFavorites.added, isEmpty);
  });

  test('overlapping IDs route removal to the correct service in both lists',
      () async {
    await cart.addCartCubit(product: catalog);
    await favorites.addFavCubit(product: catalog);
    await cart.addCartCubit(product: laptop);
    await favorites.addFavCubit(product: laptop);
    expect(remoteCart.added, ['1']);
    expect(remoteFavorites.added, ['1']);
    await cart.addToCartCubit();
    await favorites.getAllFav();
    final lines = (cart.state as CartGetSuccess).listscaR;
    final saved = (favorites.state as Favget).favorites;
    expect(lines.map((p) => p.name), ['Ring', 'Laptop']);
    expect(saved.map((p) => p.name), ['Ring', 'Laptop']);
    await cart.removeFromCartCubit(product: lines.first);
    await favorites.removeFromFavCubit(product: saved.first);
    expect(remoteCart.removed, isEmpty);
    expect(remoteFavorites.removed, isEmpty);
    await cart.removeFromCartCubit(product: lines.last);
    await favorites.removeFromFavCubit(product: saved.last);
    expect(remoteCart.removed, ['1']);
    expect(remoteFavorites.removed, ['1']);
  });

  test('saved catalog products stay visible when the laptop service is offline',
      () async {
    await cart.addCartCubit(product: catalog);
    remoteCart.offline = true;
    await cart.addToCartCubit();
    final result = cart.state as CartGetSuccess;
    expect(result.listscaR.single.name, 'Ring');
    expect(result.laptopsUnavailable, isTrue);
  });
}
