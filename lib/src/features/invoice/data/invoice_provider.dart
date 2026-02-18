import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../invoice/domain/invoice.dart';
import '../../invoice/data/invoice_repository.dart';

part 'invoice_provider.g.dart';

@riverpod
InvoiceRepository invoiceRepository(InvoiceRepositoryRef ref) {
  return InvoiceRepository(Hive.box<Invoice>('invoices'));
}

@riverpod
class InvoiceList extends _$InvoiceList {
  @override
  List<Invoice> build() {
    final repository = ref.watch(invoiceRepositoryProvider);
    return repository.getAllInvoices();
  }

  Future<void> addInvoice(Invoice invoice) async {
    final repository = ref.read(invoiceRepositoryProvider);
    await repository.addInvoice(invoice);
    ref.invalidateSelf();
  }

  Future<void> deleteInvoice(String id) async {
    final repository = ref.read(invoiceRepositoryProvider);
    await repository.deleteInvoice(id);
    ref.invalidateSelf();
  }
  
  Future<void> updateInvoice(Invoice invoice) async {
    final repository = ref.read(invoiceRepositoryProvider);
    await repository.updateInvoice(invoice);
    ref.invalidateSelf();
  }

  Future<void> markAsPaid(Invoice invoice) async {
    invoice.isPaid = true;
    await invoice.save();
    ref.invalidateSelf();
  }
}
