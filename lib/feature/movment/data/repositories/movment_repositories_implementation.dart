import 'package:stockly/core/constants/api_constants.dart';
import 'package:stockly/core/services/api_service.dart';
import 'package:stockly/feature/movment/data/model/movment_model.dart';
import 'package:stockly/feature/movment/data/repositories/movment_repositories.dart';

class MovmentRepositoriesImplementation implements MovmentRepositories {
  final ApiService _api;

  MovmentRepositoriesImplementation(this._api);

  @override
  Future<List<MovmentModel>> getMovments() async {
    final data = await _api.get(
      '${ApiConstants.restPath}/movements',
      query: {
        'select': '*,products(name)',
        'order': 'created_at.desc',
      },
    );
    return (data as List)
        .map((e) => MovmentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> addMovment({
    required String productId,
    required bool isIn,
    required int quantity,
    String? notes,
  }) async {
    await _api.post(
      '${ApiConstants.restPath}/rpc/record_movement',
      body: {
        'p_product_id': productId,
        'p_type': isIn ? 'IN' : 'OUT',
        'p_quantity': quantity,
        'p_notes': notes,
      },
    );
  }
}