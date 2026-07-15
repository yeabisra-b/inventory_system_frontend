import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stock_movement.dart';
import 'api_config.dart';

class StockMovementService {
  Future<List<StockMovement>> getAllStockMovements() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/stock_movements'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => StockMovement.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load stock movements');
    }
  }

  Future<List<StockMovement>> getStockMovementsByPartId(int partId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/stock_movements/part/$partId'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => StockMovement.fromJson(json)).toList();
    } else if (response.statusCode == 404) {
      return [];
    } else {
      throw Exception('Failed to load stock movements for part');
    }
  }

  Future<StockMovement> stockIn(
    int partId,
    int quantity, {
    String? reason,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/stock_movements/in/'),
      headers: ApiConfig.headers,
      body: jsonEncode({
        'part_id': partId,
        'quantity': quantity,
        'reason': ?reason,
      }),
    );
    if (response.statusCode == 201) {
      return StockMovement.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to register stock in');
    }
  }

  Future<StockMovement> stockOut(
    int partId,
    int quantity, {
    String? reason,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/stock_movements/out'),
      headers: ApiConfig.headers,
      body: jsonEncode({
        'part_id': partId,
        'quantity': quantity,
        'reason': ?reason,
      }),
    );
    if (response.statusCode == 201) {
      return StockMovement.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to register stock out');
    }
  }
}
