import 'package:flutter/material.dart';
import '../models/stock_movement.dart';
import '../services/stock_movement_service.dart';
import 'part_provider.dart';

class StockMovementProvider with ChangeNotifier {
  final StockMovementService _service = StockMovementService();

  List<StockMovement> _movements = [];
  bool _isLoading = false;
  String? _error;

  List<StockMovement> get movements => _movements;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadAllMovements() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _movements = await _service.getAllStockMovements();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMovementsForPart(int partId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _movements = await _service.getStockMovementsByPartId(partId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> stockIn(
    int partId,
    int quantity, {
    String? reason,
    PartProvider? partProvider,
  }) async {
    try {
      final movement = await _service.stockIn(partId, quantity, reason: reason);
      _movements.insert(0, movement); // add to top
      notifyListeners();
      // Reload parts to update the quantity in the UI
      partProvider?.loadParts();
    } catch (e) {
      throw Exception('Failed to stock in: $e');
    }
  }

  Future<void> stockOut(
    int partId,
    int quantity, {
    String? reason,
    PartProvider? partProvider,
  }) async {
    try {
      final movement = await _service.stockOut(
        partId,
        quantity,
        reason: reason,
      );
      _movements.insert(0, movement); // add to top
      notifyListeners();
      // Reload parts to update the quantity in the UI
      partProvider?.loadParts();
    } catch (e) {
      throw Exception('Failed to stock out: $e');
    }
  }
}
