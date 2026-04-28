import 'package:flutter/services.dart';

import '../models/item_model.dart';

abstract class ItemsLocalDataSource {
  Future<Map<String, ItemModel>> loadItems();
  Future<ItemModel?> getItem(String meshName);
}

class ItemsLocalDataSourceImpl implements ItemsLocalDataSource {
  ItemsLocalDataSourceImpl({required this.dataAssetPath});

  final String dataAssetPath;

  Map<String, ItemModel>? _cache;

  @override
  Future<Map<String, ItemModel>> loadItems() async {
    if (_cache != null) return _cache!;

    final jsonString = await rootBundle.loadString(dataAssetPath);
    _cache = ItemModel.fromJsonFile(jsonString);
    return _cache!;
  }

  @override
  Future<ItemModel?> getItem(String meshName) async {
    final items = await loadItems();
    return items[meshName];
  }
}
