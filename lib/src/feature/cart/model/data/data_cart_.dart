import 'package:dio/dio.dart';
import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/feature/cart/model/model/model_cart_.dart';

class DataCart {
  DataCart({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<void> add(String productId) async {
    final response = await _dio.post(
      'https://elwekala.onrender.com/cart/add',
      data: {
        'nationalId': Cash.requireNationalId(),
        'productId': productId,
        'quantity': '1',
      },
    );
    _checkResponse(response.data);
  }

  Future<List<ModelCaerts>> getAll() async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://elwekala.onrender.com/cart/allProducts',
      data: {'nationalId': Cash.requireNationalId()},
    );
    _checkResponse(response.data);
    final products = response.data!['products'] as List;
    return products
        .cast<Map<String, dynamic>>()
        .map(ModelCaerts.fromJson)
        .toList();
  }

  Future<void> remove(String productId) async {
    final response = await _dio.delete(
      'https://elwekala.onrender.com/cart/delete',
      data: {
        'nationalId': Cash.requireNationalId(),
        'productId': productId,
        'quantity': '1',
      },
    );
    _checkResponse(response.data);
  }

  void _checkResponse(dynamic data) {
    if (data is Map && data['status'] == 'error') {
      throw Exception(data['message'] ?? 'Request failed');
    }
  }
}
