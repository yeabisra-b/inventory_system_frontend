import 'package:flutter/material.dart';
import '../models/dashboard_stats.dart';
import '../models/daily_sales.dart';
import '../services/dashboard_service.dart';

class DashboardProvider with ChangeNotifier {
  final DashboardService _service = DashboardService();

  DashboardStats? _stats;
  List<DailySales> _dailySales = [];
  bool _isLoading = false;
  String? _error;

  DashboardStats? get stats => _stats;
  List<DailySales> get dailySales => _dailySales;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDashboardStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _stats = await _service.getDashboardStats();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDailySales({int days = 30}) async {
    try {
      _dailySales = await _service.getDailySales(days: days);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.getDashboardStats(),
        _service.getDailySales(),
      ]);
      _stats = results[0] as DashboardStats;
      _dailySales = results[1] as List<DailySales>;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
