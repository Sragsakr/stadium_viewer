import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/item_entity.dart';
import '../../domain/repositories/items_repository.dart';
import '../datasources/items_local_datasource.dart';

class ItemsRepositoryImpl implements ItemsRepository {
  final ItemsLocalDataSource localDataSource;

  const ItemsRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<ItemEntity>>> getAllItems() async {
    try {
      final items = await localDataSource.loadItems();
      final entities = items.values.map((m) => m.toEntity()).toList();
      return Right(entities);
    } catch (e) {
      return Left(CacheFailure('Failed to load items: $e'));
    }
  }

  @override
  Future<Either<Failure, ItemEntity>> getItemByKey(String key) async {
    try {
      final item = await localDataSource.getItem(key);
      if (item == null) {
        return Left(CacheFailure('Item "$key" not found'));
      }
      return Right(item.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to get item: $e'));
    }
  }
}
