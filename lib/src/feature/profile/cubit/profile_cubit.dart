import 'package:e_commerce_elect/src/feature/profile/cubit/profile_state.dart';
import 'package:e_commerce_elect/src/feature/profile/data/data_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this.dataProfile) : super(ProfileInitial());

  final DataProfile dataProfile;

  Future<void> postProfileData() async {
    emit(ProfileLoading());
    try {
      final user = await dataProfile.getProfile();
      if (!isClosed) emit(ProfileSuccess(profileModel: user));
    } catch (_) {
      if (!isClosed) {
        emit(ProfileError(errorMessage: 'Could not load your profile.'));
      }
    }
  }
}
