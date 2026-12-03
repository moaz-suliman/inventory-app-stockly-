import 'package:stockly/data/model/product_model.dart';
import 'package:stockly/feature/products/data/model/category_model.dart';

abstract class ProductRepositories {
  Future<List<ProductModel>> getProducts();

  Future<List<CategoryModel>> getCategories();

  // initialQuantity > 0 creates a Stock In movement after the product is created.
  Future<ProductModel> addProduct(
    ProductModel product, {
    int initialQuantity = 0,
  });

  Future<ProductModel> updateProduct(String id, ProductModel product);

  Future<void> deleteProduct(String id);
}