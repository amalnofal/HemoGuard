import 'dart:developer';

import 'package:dio/dio.dart';
import '../models/prediction_model.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  final String _baseUrl = "http://192.168.1.5:8000/predict";

  Future<PredictionResult?> predictAnemia(Map<String, double> cbcData) async {
    try {
      final response = await _dio.post(_baseUrl, data: cbcData);

      if (response.statusCode == 200) {
        return PredictionResult.fromJson(response.data);
      }
    } on DioException catch (e) {
      log("Dio Error: ${e.message}");
      if (e.response != null) log("Server Data: ${e.response?.data}");
    }
    return null;
  }
}
