import 'package:flutter/material.dart';
import 'package:stockly/core/services/api_exception.dart';
import 'package:stockly/data/model/product_model.dart';
import 'package:stockly/feature/products/data/repositories/product_repositories.dart';

class HomePageProvider extends ChangeNotifier {
  final ProductRepositories _repository;

  HomePageProvider(this._repository);

  List<ProductModel> _products = [];
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasData => _products.isNotEmpty;

  int get totalProducts => _products.length;

  // Business rule: low stock when quantity <= min_quantity.
  int get lowStockCount =>
      _products.where((p) => p.quantity <= p.minQuantity).length;

  double get inventoryValue =>
      _products.fold(0.0, (sum, p) => sum + p.price * p.quantity);

  int get categoriesCount =>
      _products.map((p) => p.categoryId).whereType<int>().toSet().length;

  // The repository returns products ordered by created_at descending.
  List<ProductModel> get recentProducts => _products.take(3).toList();

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _repository.getProducts();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unexpected error, please try again';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}