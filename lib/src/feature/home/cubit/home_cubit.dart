import 'package:e_commerce_elect/src/feature/home/cubit/home_state.dart';
import 'package:e_commerce_elect/src/feature/home/model/data/data_post.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ElectronicsCubit extends Cubit<ElectronicsState> {
  ElectronicsCubit(this.dataElectronics) : super(ElectronicsInitial());
  final DataElectronics dataElectronics;

  Future<void> getDataElectronicsCubit({required String endPoint}) async {
    emit(ElectronicsLoading());
    try {
      final products = await dataElectronics.getDataElectronics(
        endPoint: endPoint,
      );
      if (!isClosed) emit(ElectronicsSuccess(getdataElectronics: products));
    } catch (_) {
      if (!isClosed)
        emit(
          ElectronicsFailure(
            errorMessage: 'Check your connection and try again.',
          ),
        );
    }
  }
}
