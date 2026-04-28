import 'dart:convert';

import '../../domain/entities/item_entity.dart';

class ItemModel {
  final String key;
  final Map<String, dynamic> data;

  const ItemModel({
    required this.key,
    required this.data,
  });

  String? get nameAr => data['name_ar'] as String?;
  String? get nameEn => data['name_en'] as String?;
  String? get description => data['description'] as String?;

  T? get<T>(String field) => data[field] as T?;

  ItemEntity toEntity() => ItemEntity(
        key: key,
        data: Map<String, dynamic>.from(data),
      );

  static Map<String, ItemModel> fromJsonFile(String jsonString) {
    final Map<String, dynamic> raw = jsonDecode(jsonString) as Map<String, dynamic>;
    return raw.map(
      (k, v) => MapEntry(
        k,
        ItemModel(
          key: k,
          data: Map<String, dynamic>.from(v as Map),
        ),
      ),
    );
  }
}
