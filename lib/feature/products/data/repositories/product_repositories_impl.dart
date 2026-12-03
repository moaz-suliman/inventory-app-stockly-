import 'package:stockly/core/constants/api_constants.dart';
import 'package:stockly/core/services/api_service.dart';
import 'package:stockly/data/model/product_model.dart';
import 'package:stockly/feature/products/data/model/category_model.dart';
import 'package:stockly/feature/products/data/repositories/product_repositories.dart';

class ProductRepositoriesImpl implements ProductRepositories {
  final ApiService _api;

  ProductRepositoriesImpl(this._api);

  static const _productsPath = '${ApiConstants.restPath}/products';

  @override
  Future<List<ProductModel>> getProducts() async {
    final data = await _api.get(
      _productsPath,
      query: {
        // categories(name) embeds the related category thanks to the foreign key.
        'select': '*,categories(name)',
        'order': 'created_at.desc',
      },
    );
    return (data as List)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final data = await _api.get(
      '${ApiConstants.restPath}/categories',
      query: {'order': 'name.asc'},
    );
    return (data as List)
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ProductModel> addProduct(
    ProductModel product, {
    int initialQuantity = 0,
  }) async {
    final data = await _api.post(
      _productsPath,
      body: product.toJson(),
      // Ask Supabase to return the inserted row.
      extraHeaders: {'Prefer': 'return=representation'},
    );
    final created = ProductModel.fromJson((data as List).first);

    if (initialQuantity > 0) {
      await _api.post(
        '${ApiConstants.restPath}/rpc/record_movement',
        body: {
          'p_product_id': created.id,
          'p_type': 'IN',
          'p_quantity': initialQuantity,
          'p_notes': 'Initial stock',
        },
      );
    }
    return created;
  }

  @override
  Future<ProductModel> updateProduct(String id, ProductModel product) async {
    final data = await _api.patch(
      _productsPath,
      query: {'id': 'eq.$id'},
      body: product.toJson(),
      extraHeaders: {'Prefer': 'return=representation'},
    );
    return ProductModel.fromJson((data as List).first);
  }

  @override
  Future<void> deleteProduct(String id) async {
    await _api.delete(_productsPath, query: {'id': 'eq.$id'});
  }
}