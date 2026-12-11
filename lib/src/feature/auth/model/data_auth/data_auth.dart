import 'package:dio/dio.dart';
import 'package:e_commerce_elect/src/core/helper/cash_data.dart';

class DataAuth {
  final Dio dio = Dio();

  Future<Map<String, dynamic>> postData({
    required String name,
    required String email,
    required String phone,
    required String nationalId,
    required String gender,
    required String password,
    required String token,
    required String? profileImage,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      'https://elwekala.onrender.com/user/register',
      data: {
        'name': name,
        'email': email,
        'phone': phone,
        'nationalId': nationalId,
        'gender': gender,
        'password': password,
        'token': token,
        'profileImage': profileImage,
      },
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> loginData({
    required String email,
    required String password,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      'https://elwekala.onrender.com/user/login',
      data: {'email': email, 'password': password},
    );
    final data = response.data!;
    if (data['status'] == 'success') {
      final user = data['user'] as Map<String, dynamic>;
      await Cash.saveSession(
        user['token'] as String,
        user['nationalId'] as String,
      );
    }
    return data;
  }
}
