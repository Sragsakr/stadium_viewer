part of 'items_bloc.dart';

abstract class ItemsEvent extends Equatable {
  const ItemsEvent();
  @override
  List<Object?> get props => [];
}

class ItemsLoaded extends ItemsEvent {
  const ItemsLoaded();
}

class ItemTapped extends ItemsEvent {
  final String meshName;
  const ItemTapped(this.meshName);
  @override
  List<Object?> get props => [meshName];
}

class ItemPanelClosed extends ItemsEvent {
  const ItemPanelClosed();
}

class ItemsNotFoundAck extends ItemsEvent {
  const ItemsNotFoundAck();
}
