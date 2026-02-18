// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$clientRepositoryHash() => r'3043680990eac0c4495f2f2a251a90728e931b3f';

/// See also [clientRepository].
@ProviderFor(clientRepository)
final clientRepositoryProvider = AutoDisposeProvider<ClientRepository>.internal(
  clientRepository,
  name: r'clientRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$clientRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ClientRepositoryRef = AutoDisposeProviderRef<ClientRepository>;
String _$clientListHash() => r'929e19ff62b1b12f8a25fd3aca218b3e4209a15b';

/// See also [ClientList].
@ProviderFor(ClientList)
final clientListProvider =
    AutoDisposeNotifierProvider<ClientList, List<Client>>.internal(
  ClientList.new,
  name: r'clientListProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$clientListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$ClientList = AutoDisposeNotifier<List<Client>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
