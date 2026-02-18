import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../inventory/domain/inventory_item.dart';
import '../../inventory/data/inventory_repository.dart';

part 'inventory_provider.g.dart';

@riverpod
InventoryRepository inventoryRepository(InventoryRepositoryRef ref) {
  return InventoryRepository(Hive.box<InventoryItem>('inventory'));
}

@riverpod
class InventoryList extends _$InventoryList {
  @override
  List<InventoryItem> build() {
    final repository = ref.watch(inventoryRepositoryProvider);
    return repository.getAllItems();
  }

  Future<void> addItem(InventoryItem item) async {
    final repository = ref.read(inventoryRepositoryProvider);
    await repository.addItem(item);
    ref.invalidateSelf(); // Refresh list
  }
  
  Future<void> updateItem(InventoryItem item) async {
    final repository = ref.read(inventoryRepositoryProvider);
    await repository.updateItem(item);
    ref.invalidateSelf();
  }

  Future<void> deleteItem(String id) async {
    final repository = ref.read(inventoryRepositoryProvider);
    await repository.deleteItem(id);
    ref.invalidateSelf();
  }
}
