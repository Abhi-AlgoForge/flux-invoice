import 'package:hive_flutter/hive_flutter.dart';
import '../domain/client.dart';

class ClientRepository {
  final Box<Client> _box;

  ClientRepository(this._box);

  List<Client> getAllClients() => _box.values.toList();

  Future<void> addClient(Client client) async {
    await _box.put(client.id, client);
  }

  Future<void> updateClient(Client client) async {
    await client.save();
  }

  Future<void> deleteClient(String id) async {
    await _box.delete(id);
  }
}
