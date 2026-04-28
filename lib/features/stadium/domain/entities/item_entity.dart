import 'package:equatable/equatable.dart';

class ItemEntity extends Equatable {
  final String key;
  final Map<String, dynamic> data;

  const ItemEntity({
    required this.key,
    required this.data,
  });

  String? get nameAr => data['name_ar'] as String?;
  String? get nameEn => data['name_en'] as String?;
  String? get description => data['description'] as String?;

  T? get<T>(String field) => data[field] as T?;

  /// Legacy stadium: `type == structure` is not tappable. Override with `selectable: false` in JSON.
  bool get isSelectable {
    final explicit = data['selectable'];
    if (explicit is bool) return explicit;
    final type = data['type'] as String?;
    if (type == 'structure') return false;
    return true;
  }

  @override
  List<Object?> get props => [key, data];
}
