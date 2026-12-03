import 'package:flutter/material.dart';
import 'package:stockly/core/services/api_exception.dart';
import 'package:stockly/data/model/product_model.dart';
import 'package:stockly/feature/products/data/model/category_model.dart';
import 'package:stockly/feature/products/data/repositories/product_repositories.dart';

class ProductProvider extends ChangeNotifier {
  final ProductRepositories _repository;

  ProductProvider(this._repository);

  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _error;

  // null means "All".
  int? _selectedCategoryId;
  String _searchQuery = '';

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int? get selectedCategoryId => _selectedCategoryId;
  List<ProductModel> get allProducts => _products;

  // Filtering happens locally on the loaded list.
  List<ProductModel> get filteredProducts {
    return _products.where((p) {
      final matchesCategory =
          _selectedCategoryId == null || p.categoryId == _selectedCategoryId;
      final matchesSearch =
          p.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void selectCategory(int? id) {
    _selectedCategoryId = id;
    notifyListeners();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getProducts(),
        _repository.getCategories(),
      ]);
      _products = results[0] as List<ProductModel>;
      _categories = results[1] as List<CategoryModel>;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unexpected error, please try again';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addProduct(ProductModel product, {int initialQuantity = 0}) {
    return _mutate(
      () => _repository.addProduct(product, initialQuantity: initialQuantity),
    );
  }

  Future<bool> updateProduct(String id, ProductModel product) {
    return _mutate(() => _repository.updateProduct(id, product));
  }

  Future<bool> deleteProduct(String id) {
    return _mutate(() => _repository.deleteProduct(id));
  }

  // Runs a write operation, then reloads the list so the UI shows real data.
  Future<bool> _mutate(Future<void> Function() action) async {
    _error = null;
    try {
      await action();
      await loadAll();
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