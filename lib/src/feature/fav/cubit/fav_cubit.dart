import 'package:e_commerce_elect/src/feature/fav/cubit/fav_state.dart';
import 'package:e_commerce_elect/src/feature/fav/data/data_fav.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FavCubit extends Cubit<FavState> {
  FavCubit() : super(FavInitial());

  final FavData favData = FavData();
  static FavCubit get(context) => BlocProvider.of(context);

  Future<void> addFavCubit({required String productId}) async {
    emit(FavLoading());
    try {
      await favData.add(productId);
      if (!isClosed) emit(FavSuccess());
    } catch (_) {
      if (!isClosed) emit(FavFailure());
    }
  }

  Future<void> getAllFav() async {
    emit(FavLoading());
    try {
      final products = await favData.getAll();
      if (!isClosed) emit(Favget(favorites: products));
    } catch (_) {
      if (!isClosed) emit(FavFailure());
    }
  }

  Future<void> removeFromFavCubit({required String productId}) async {
    emit(FavLoading());
    try {
      await favData.remove(productId);
      if (!isClosed) await getAllFav();
    } catch (_) {
      if (!isClosed) emit(FavFailure());
    }
  }
}
