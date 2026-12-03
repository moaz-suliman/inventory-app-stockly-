import 'package:stockly/feature/movment/data/model/movment_model.dart';

abstract class MovmentRepositories {
  Future<List<MovmentModel>> getMovments();

  // Calls the record_movement RPC: it updates the product quantity and
  // inserts the movement in one database transaction.
  Future<void> addMovment({
    required String productId,
    required bool isIn,
    required int quantity,
    String? notes,
  });
}