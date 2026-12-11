import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/core/shopping/shop_product.dart';
import 'package:e_commerce_elect/src/feature/cart/cubit/cart_state.dart';
import 'package:e_commerce_elect/src/feature/cart/model/data/data_cart_.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit({DataCart? cart})
      : cart = cart ?? DataCart(),
        super(CartInitial());

  final DataCart cart;
  static CartCubit get(context) => BlocProvider.of(context);

  Future<void> addCartCubit({required ShopProduct product}) async {
    emit(CartLoading());
    try {
      if (product.fromCatalog) {
        await Cash.selections.addToBag(Cash.requireNationalId(), product);
      } else {
        await cart.add(product.id);
      }
      if (!isClosed) emit(CartSuccess());
    } catch (_) {
      if (!isClosed) emit(CartFailure());
    }
  }

  Future<void> addToCartCubit() async {
    emit(CartLoading());
    try {
      final owner = Cash.requireNationalId();
      final products = Cash.selections.bag(owner);
      var laptopsUnavailable = false;
      try {
        products.addAll(
          await cart.getAll().timeout(const Duration(seconds: 10)),
        );
      } catch (_) {
        if (products.isEmpty) rethrow;
        laptopsUnavailable = true;
      }
      if (!isClosed && Cash.nationalId == owner) {
        emit(
          CartGetSuccess(
            listscaR: products,
            laptopsUnavailable: laptopsUnavailable,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) emit(CartFailure());
    }
  }

  Future<void> removeFromCartCubit({required ShopProduct product}) async {
    emit(CartLoading());
    try {
      if (product.fromCatalog) {
        await Cash.selections.removeOne(Cash.requireNationalId(), product);
      } else {
        await cart.remove(product.id);
      }
      if (!isClosed) await addToCartCubit();
    } catch (_) {
      if (!isClosed) emit(CartFailure());
    }
  }
}
