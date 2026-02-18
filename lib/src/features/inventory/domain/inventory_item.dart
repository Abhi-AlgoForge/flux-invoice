import 'package:hive/hive.dart';

part 'inventory_item.g.dart';

@HiveType(typeId: 1)
class InventoryItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double price;

  @HiveField(3)
  String unit; // e.g., 'pcs', 'kg', 'hr'

  @HiveField(4)
  String? description;

  @HiveField(5)
  String? currency;

  InventoryItem({
    required this.id,
    required this.name,
    required this.price,
    this.unit = 'pcs',
    this.description,
    this.currency,
  });
}
