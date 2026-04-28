part of 'items_bloc.dart';

abstract class ItemsState extends Equatable {
  const ItemsState();
  @override
  List<Object?> get props => [];
}

class ItemsInitial extends ItemsState {
  const ItemsInitial();
}

class ItemsLoading extends ItemsState {
  const ItemsLoading();
}

class ItemsReady extends ItemsState {
  final List<ItemEntity> items;
  final ItemEntity? selectedItem;

  /// Mesh name with no JSON entry — UI may show a snackbar then dispatch [ItemsNotFoundAck].
  final String? lastNotFoundKey;

  const ItemsReady({
    required this.items,
    this.selectedItem,
    this.lastNotFoundKey,
  });

  ItemsReady copyWith({
    List<ItemEntity>? items,
    ItemEntity? selectedItem,
    bool clearSelection = false,
    String? lastNotFoundKey,
    bool clearLastNotFound = false,
  }) {
    return ItemsReady(
      items: items ?? this.items,
      selectedItem: clearSelection ? null : selectedItem ?? this.selectedItem,
      lastNotFoundKey: clearLastNotFound ? null : (lastNotFoundKey ?? this.lastNotFoundKey),
    );
  }

  @override
  List<Object?> get props => [items, selectedItem, lastNotFoundKey];
}

class ItemsError extends ItemsState {
  final String message;
  const ItemsError(this.message);
  @override
  List<Object?> get props => [message];
}
