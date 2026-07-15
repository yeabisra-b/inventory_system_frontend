import 'package:flutter/material.dart';
import '../models/part.dart';
import '../services/part_service.dart';

enum ActiveFilter { active, inactive, all }
enum PartSortOption { name, priceAsc, priceDesc, quantityAsc, quantityDesc, recentlyAdded }

class PartProvider with ChangeNotifier {
  final PartService _service = PartService();

  List<Part> _parts = [];
  bool _isLoading = false;
  String? _error;
  String? _selectedCategory;
  ActiveFilter _activeFilter = ActiveFilter.active;
  PartSortOption _sortOption = PartSortOption.recentlyAdded;

  List<Part> get parts {
    var filtered = List<Part>.from(_parts);

    if (_activeFilter == ActiveFilter.active) {
      filtered = filtered.where((p) => p.isActive).toList();
    } else if (_activeFilter == ActiveFilter.inactive) {
      filtered = filtered.where((p) => !p.isActive).toList();
    }

    if (_selectedCategory != null) {
      filtered = filtered
          .where((p) => p.category == _selectedCategory)
          .toList();
    }

    // Apply sorting
    switch (_sortOption) {
      case PartSortOption.name:
        filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case PartSortOption.priceAsc:
        filtered.sort((a, b) => a.unitPrice.compareTo(b.unitPrice));
        break;
      case PartSortOption.priceDesc:
        filtered.sort((a, b) => b.unitPrice.compareTo(a.unitPrice));
        break;
      case PartSortOption.quantityAsc:
        filtered.sort((a, b) => a.quantity.compareTo(b.quantity));
        break;
      case PartSortOption.quantityDesc:
        filtered.sort((a, b) => b.quantity.compareTo(a.quantity));
        break;
      case PartSortOption.recentlyAdded:
        // Assuming recently added means the largest ID or parsing createdAt if available
        filtered.sort((a, b) => b.id.compareTo(a.id));
        break;
    }

    return filtered;
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedCategory => _selectedCategory;
  ActiveFilter get activeFilter => _activeFilter;
  PartSortOption get sortOption => _sortOption;

  void setSortOption(PartSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setActiveFilter(ActiveFilter filter) {
    _activeFilter = filter;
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

  Future<void> deactivatePart(int id) async {
    try {
      await _service.deactivatePart(id);
      final index = _parts.indexWhere((p) => p.id == id);
      if (index != -1) {
        _parts[index] = _parts[index].copyWith(isActive: false);
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> activatePart(int id) async {
    try {
      await _service.activatePart(id);
      final index = _parts.indexWhere((p) => p.id == id);
      if (index != -1) {
        _parts[index] = _parts[index].copyWith(isActive: true);
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }
}
