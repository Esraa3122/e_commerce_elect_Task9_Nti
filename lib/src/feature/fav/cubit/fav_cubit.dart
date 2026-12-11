import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/core/shopping/shop_product.dart';
import 'package:e_commerce_elect/src/feature/fav/cubit/fav_state.dart';
import 'package:e_commerce_elect/src/feature/fav/data/data_fav.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FavCubit extends Cubit<FavState> {
  FavCubit({FavData? favData})
      : favData = favData ?? FavData(),
        super(FavInitial());

  final FavData favData;
  static FavCubit get(context) => BlocProvider.of(context);

  Future<void> addFavCubit({required ShopProduct product}) async {
    emit(FavLoading());
    try {
      if (product.fromCatalog) {
        await Cash.selections.setFavorite(
          Cash.requireNationalId(),
          product,
          true,
        );
      } else {
        await favData.add(product.id);
      }
      if (!isClosed) emit(FavSuccess());
    } catch (_) {
      if (!isClosed) emit(FavFailure());
    }
  }

  Future<void> getAllFav() async {
    emit(FavLoading());
    try {
      final owner = Cash.requireNationalId();
      final products = Cash.selections.favorites(owner);
      var laptopsUnavailable = false;
      try {
        products.addAll(
          await favData.getAll().timeout(const Duration(seconds: 10)),
        );
      } catch (_) {
        if (products.isEmpty) rethrow;
        laptopsUnavailable = true;
      }
      if (!isClosed && Cash.nationalId == owner) {
        emit(
          Favget(favorites: products, laptopsUnavailable: laptopsUnavailable),
        );
      }
    } catch (_) {
      if (!isClosed) emit(FavFailure());
    }
  }

  Future<void> removeFromFavCubit({required ShopProduct product}) async {
    emit(FavLoading());
    try {
      if (product.fromCatalog) {
        await Cash.selections.setFavorite(
          Cash.requireNationalId(),
          product,
          false,
        );
      } else {
        await favData.remove(product.id);
      }
      if (!isClosed) await getAllFav();
    } catch (_) {
      if (!isClosed) emit(FavFailure());
    }
  }
}
