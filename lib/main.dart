import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'src/app.dart';
import 'src/features/clients/domain/client.dart';
import 'src/features/inventory/domain/inventory_item.dart';
import 'src/features/invoice/domain/invoice.dart';
import 'src/features/settings/domain/user_profile.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Adapters
  Hive.registerAdapter(UserProfileAdapter());
  Hive.registerAdapter(InventoryItemAdapter());
  Hive.registerAdapter(InvoiceAdapter());
  Hive.registerAdapter(InvoiceItemAdapter());
  Hive.registerAdapter(ClientAdapter());

  // Open Boxes
  await Hive.openBox<UserProfile>('settings');
  await Hive.openBox<InventoryItem>('inventory');
  await Hive.openBox<Invoice>('invoices');
  await Hive.openBox<Client>('clients');
  await Hive.openBox('exchange_rates'); // untyped — stores Map<String, double>

  runApp(const ProviderScope(child: InvoiceApp()));
}
