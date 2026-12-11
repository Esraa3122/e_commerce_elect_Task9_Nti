import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e_commerce_elect/src/feature/auth/cubit/auth_state.dart';
import 'package:e_commerce_elect/src/feature/auth/model/data_auth/data_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  final DataAuth authData = DataAuth();
  final ImagePicker picker = ImagePicker();
  Uint8List? image;

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String nationalId,
    required String gender,
    required String password,
    required String token,
  }) =>
      _submit(
        () => authData.postData(
          name: name,
          email: email,
          phone: phone,
          nationalId: nationalId,
          gender: gender,
          password: password,
          token: token,
          profileImage: image == null ? null : base64Encode(image!),
        ),
      );

  Future<void> login({required String email, required String password}) =>
      _submit(() => authData.loginData(email: email, password: password));

  Future<void> _submit(Future<Map<String, dynamic>> Function() request) async {
    if (state is AuthLoading) return;
    emit(AuthLoading());
    try {
      final data = await request();
      if (isClosed) return;
      final message = data['message']?.toString();
      if (data['status'] == 'success') {
        emit(AuthSuccess(message ?? 'Success'));
      } else {
        emit(AuthFailure(message ?? 'Request failed. Please try again.'));
      }
    } on DioException catch (error) {
      final data = error.response?.data;
      if (!isClosed) {
        emit(
          AuthFailure(
            data is Map && data['message'] is String
                ? data['message'] as String
                : 'Could not connect. Please try again.',
          ),
        );
      }
    } catch (_) {
      if (!isClosed) emit(AuthFailure('Unable to complete the request.'));
    }
  }

  Future<void> addImage() async {
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null || isClosed) return;
    final bytes = await file.readAsBytes();
    if (isClosed) return;
    image = bytes;
    emit(ChooseImage());
  }
}
