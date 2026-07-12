import 'package:flutter/material.dart';
import '../models/part.dart';
import '../services/part_service.dart';

class PartProvider with ChangeNotifier {
  final PartService _service = PartService();

  List<Part> _parts = [];
  bool _isLoading = false;
  String? _error;
  String? _selectedCategory;

  List<Part> get parts {
    if (_selectedCategory == null) return _parts;
    return _parts.where((p) => p.category == _selectedCategory).toList();
  }
  
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedCategory => _selectedCategory;

  void setCategoryFilter(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> loadParts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _parts = await _service.getParts();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchParts(String query, {String? category}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _parts = await _service.searchParts(query, category: category);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addPart(Part part) async {
    try {
      final newPart = await _service.createPart(part);
      _parts.add(newPart);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updatePart(int id, Part part) async {
    try {
      final updatedPart = await _service.updatePart(id, part);
      final index = _parts.indexWhere((p) => p.id == id);
      if (index != -1) {
        _parts[index] = updatedPart;
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePart(int id) async {
    try {
      await _service.deletePart(id);
      _parts.removeWhere((p) => p.id == id);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}
