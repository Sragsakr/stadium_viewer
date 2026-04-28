import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/item_entity.dart';
import '../repositories/items_repository.dart';

class GetAllItems implements UseCase<List<ItemEntity>, NoParams> {
  final ItemsRepository repository;
  const GetAllItems(this.repository);

  @override
  Future<Either<Failure, List<ItemEntity>>> call(NoParams params) {
    return repository.getAllItems();
  }
}

class GetItemByKey implements UseCase<ItemEntity, ItemKeyParams> {
  final ItemsRepository repository;
  const GetItemByKey(this.repository);

  @override
  Future<Either<Failure, ItemEntity>> call(ItemKeyParams params) {
    return repository.getItemByKey(params.key);
  }
}

class ItemKeyParams extends Equatable {
  final String key;
  const ItemKeyParams(this.key);

  @override
  List<Object?> get props => [key];
}
