import 'package:e_commerce_elect/src/feature/cart/cubit/cart_state.dart';
import 'package:e_commerce_elect/src/feature/cart/model/data/data_cart_.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial());

  final DataCart cart = DataCart();
  static CartCubit get(context) => BlocProvider.of(context);

  Future<void> addCartCubit({required String productId}) async {
    emit(CartLoading());
    try {
      await cart.add(productId);
      if (!isClosed) emit(CartSuccess());
    } catch (_) {
      if (!isClosed) emit(CartFailure());
    }
  }

  Future<void> addToCartCubit() async {
    emit(CartLoading());
    try {
      final products = await cart.getAll();
      if (!isClosed) emit(CartGetSuccess(listscaR: products));
    } catch (_) {
      if (!isClosed) emit(CartFailure());
    }
  }

  Future<void> removeFromCartCubit({required String productId}) async {
    emit(CartLoading());
    try {
      await cart.remove(productId);
      if (!isClosed) await addToCartCubit();
    } catch (_) {
      if (!isClosed) emit(CartFailure());
    }
  }
}
