import 'package:hive_flutter/hive_flutter.dart';
import '../domain/inventory_item.dart';

class InventoryRepository {
  final Box<InventoryItem> _box;

  InventoryRepository(this._box);

  List<InventoryItem> getAllItems() {
    return _box.values.toList();
  }

  Future<void> addItem(InventoryItem item) async {
    await _box.put(item.id, item);
  }

  Future<void> updateItem(InventoryItem item) async {
    await item.save();
  }

  Future<void> deleteItem(String id) async {
    await _box.delete(id);
  }
}
