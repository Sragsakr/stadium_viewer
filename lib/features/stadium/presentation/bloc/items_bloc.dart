import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/item_entity.dart';
import '../../domain/usecases/get_items.dart';
import '../../../../core/usecases/usecase.dart';

part 'items_event.dart';
part 'items_state.dart';

class ItemsBloc extends Bloc<ItemsEvent, ItemsState> {
  final GetAllItems getAllItems;
  final GetItemByKey getItemByKey;

  ItemsBloc({
    required this.getAllItems,
    required this.getItemByKey,
  }) : super(const ItemsInitial()) {
    on<ItemsLoaded>(_onItemsLoaded);
    on<ItemTapped>(_onItemTapped);
    on<ItemPanelClosed>(_onItemPanelClosed);
    on<ItemsNotFoundAck>(_onNotFoundAck);
  }

  Future<void> _onItemsLoaded(
    ItemsLoaded event,
    Emitter<ItemsState> emit,
  ) async {
    emit(const ItemsLoading());

    final result = await getAllItems(const NoParams());
    result.fold(
      (failure) => emit(ItemsError(failure.message)),
      (items) => emit(ItemsReady(items: items)),
    );
  }

  Future<void> _onItemTapped(
    ItemTapped event,
    Emitter<ItemsState> emit,
  ) async {
    if (state is! ItemsReady) return;
    final current = state as ItemsReady;

    final result = await getItemByKey(ItemKeyParams(event.meshName));
    result.fold(
      (_) => emit(current.copyWith(
        clearSelection: true,
        lastNotFoundKey: event.meshName,
      )),
      (item) {
        if (item.isSelectable) {
          emit(current.copyWith(
            selectedItem: item,
            lastNotFoundKey: null,
          ));
        }
      },
    );
  }

  void _onItemPanelClosed(
    ItemPanelClosed event,
    Emitter<ItemsState> emit,
  ) {
    if (state is ItemsReady) {
      emit((state as ItemsReady).copyWith(clearSelection: true));
    }
  }

  void _onNotFoundAck(
    ItemsNotFoundAck event,
    Emitter<ItemsState> emit,
  ) {
    if (state is ItemsReady) {
      emit((state as ItemsReady).copyWith(clearLastNotFound: true));
    }
  }
}
