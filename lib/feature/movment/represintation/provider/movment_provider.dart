import 'package:flutter/material.dart';
import 'package:stockly/core/services/api_exception.dart';
import 'package:stockly/feature/movment/data/model/movment_model.dart';
import 'package:stockly/feature/movment/data/repositories/movment_repositories.dart';

class MovmentProvider extends ChangeNotifier {
  final MovmentRepositories _repository;

  MovmentProvider(this._repository);

  List<MovmentModel> _movments = [];
  bool _isLoading = false;
  String? _error;

  // 'All', 'Stock In' or 'Stock Out' (same labels used by the chips).
  String _selectedFilter = 'All';

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedFilter => _selectedFilter;
  bool get hasData => _movments.isNotEmpty;

  List<MovmentModel> get filteredMovments {
    switch (_selectedFilter) {
      case 'Stock In':
        return _movments.where((m) => m.isIn).toList();
      case 'Stock Out':
        return _movments.where((m) => !m.isIn).toList();
      default:
        return _movments;
    }
  }

  void selectFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _movments = await _repository.getMovments();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unexpected error, please try again';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Returns true on success. On failure, [error] holds the server message
  // (for example: "Not enough stock. Available: 3").
  Future<bool> addMovment({
    required String productId,
    required bool isIn,
    required int quantity,
    String? notes,
  }) async {
    _error = null;
    try {
      await _repository.addMovment(
        productId: productId,
        isIn: isIn,
        quantity: quantity,
        notes: notes,
      );
      await load();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unexpected error, please try again';
    }
    notifyListeners();
    return false;
  }
}