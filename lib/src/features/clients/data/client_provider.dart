import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../domain/client.dart';
import 'client_repository.dart';

part 'client_provider.g.dart';

@riverpod
ClientRepository clientRepository(ClientRepositoryRef ref) {
  return ClientRepository(Hive.box<Client>('clients'));
}

@riverpod
class ClientList extends _$ClientList {
  @override
  List<Client> build() {
    final repository = ref.watch(clientRepositoryProvider);
    return repository.getAllClients();
  }

  Future<void> addClient(Client client) async {
    await ref.read(clientRepositoryProvider).addClient(client);
    ref.invalidateSelf();
  }

  Future<void> updateClient(Client client) async {
    await ref.read(clientRepositoryProvider).updateClient(client);
    ref.invalidateSelf();
  }

  Future<void> deleteClient(String id) async {
    await ref.read(clientRepositoryProvider).deleteClient(id);
    ref.invalidateSelf();
  }
}
