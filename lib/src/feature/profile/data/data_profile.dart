import 'package:dio/dio.dart';
import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/feature/profile/model/profile_model.dart';

class DataProfile {
  final Dio dio = Dio();

  Future<ProfileModel> getProfile() async {
    final response = await dio.post<Map<String, dynamic>>(
      'https://elwekala.onrender.com/user/profile',
      data: {'token': Cash.token},
    );
    return ProfileModel.fromJSON(response.data!);
  }
}
