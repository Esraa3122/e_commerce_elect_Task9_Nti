import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:e_commerce_elect/src/feature/laps/cubit/home_lap_state.dart';
import 'package:e_commerce_elect/src/feature/laps/data/data_model.dart';

class HomeLapCubit extends Cubit<HomeLapState> {
  HomeLapCubit() : super(HomeLapInitial());
  final LapDataCat cat = LapDataCat();
  Future<void> getAllLapCubit() async {
    emit(HomeLapLoading());
    try {
      final laptops = await cat.getAlLLap();
      if (!isClosed) emit(HomeLapSucces(listLap: laptops));
    } catch (_) {
      if (!isClosed) emit(HomeLapFailure());
    }
  }
}
