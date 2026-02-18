// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$invoiceRepositoryHash() => r'4a1f8e1b0e458a04d10908617a6d7a2a227ab30a';

/// See also [invoiceRepository].
@ProviderFor(invoiceRepository)
final invoiceRepositoryProvider =
    AutoDisposeProvider<InvoiceRepository>.internal(
  invoiceRepository,
  name: r'invoiceRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$invoiceRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef InvoiceRepositoryRef = AutoDisposeProviderRef<InvoiceRepository>;
String _$invoiceListHash() => r'e020c34bfb32b6a4b4fbb2ab9860f27bf9791369';

/// See also [InvoiceList].
@ProviderFor(InvoiceList)
final invoiceListProvider =
    AutoDisposeNotifierProvider<InvoiceList, List<Invoice>>.internal(
  InvoiceList.new,
  name: r'invoiceListProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$invoiceListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$InvoiceList = AutoDisposeNotifier<List<Invoice>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
