import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/dashboard_stats.dart';
import '../models/daily_sales.dart';
import 'api_config.dart';

class DashboardService {
  Future<DashboardStats> getDashboardStats() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/dashboard'),
    );
    if (response.statusCode == 200) {
      return DashboardStats.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load dashboard stats');
    }
  }

  Future<List<DailySales>> getDailySales({int days = 30}) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/dashboard/daily-sales?days=$days'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DailySales.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load daily sales');
    }
  }
}
