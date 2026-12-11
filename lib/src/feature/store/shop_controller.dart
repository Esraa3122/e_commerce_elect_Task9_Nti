import 'package:flutter/material.dart';
import '../../core/helper/cash_data.dart';
import '../../core/shopping/shop_product.dart';
import '../cart/model/model/model_cart_.dart';
import '../fav/model/model_fav.dart';

class ShopController extends ChangeNotifier {
  String get owner => Cash.nationalId ?? 'guest';
  List<ModelCaerts> get bag => Cash.selections.bag(owner);
  List<ModelFav> get favorites => Cash.selections.favorites(owner);
  int get count => bag.fold(0, (n, p) => n + p.quantity.toInt());
  bool saved(String id) => favorites.any((p) => p.id == id);
  final Set<String> _busy = {};
  bool busy(String key) => _busy.contains(key);
  void reloadAccount() => notifyListeners();

  Future<void> change(
      BuildContext context, ShopProduct product, String action) async {
    final key = '$action/${product.id}';
    if (!_busy.add(key)) return;
    notifyListeners();
    try {
      final account = owner;
      switch (action) {
        case 'save':
          await Cash.selections
              .setFavorite(account, product, !saved(product.id));
        case 'add':
          await Cash.selections.addToBag(account, product);
        case 'remove':
          await Cash.selections.removeOne(account, product);
        default:
          throw ArgumentError.value(action);
      }
      if (context.mounted && action == 'add') {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
              content: Text('${product.name} added to bag'),
              duration: const Duration(milliseconds: 1200)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not save this change. Try again.')));
      }
    } finally {
      _busy.remove(key);
      notifyListeners();
    }
  }
}

class ShopScope extends InheritedNotifier<ShopController> {
  const ShopScope(
      {super.key, required ShopController controller, required super.child})
      : super(notifier: controller);
  static ShopController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShopScope>()!.notifier!;
}
