import 'package:dio/dio.dart';
import 'package:e_commerce_elect/src/feature/laps/model/model.dart';

class LapDataCat {
  final Dio dio = Dio();
  Future<List<ModelLapCategory>> getAlLLap() async {
    final response = await dio.get<Map<String, dynamic>>(
      'https://elwekala.onrender.com/product/Laptops',
    );
    final products = response.data!['product'] as List;
    return products
        .cast<Map<String, dynamic>>()
        .map(ModelLapCategory.fromJson)
        .toList();
  }
}
