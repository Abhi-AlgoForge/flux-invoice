import 'package:hive_flutter/hive_flutter.dart';
import '../domain/invoice.dart';

class InvoiceRepository {
  final Box<Invoice> _box;

  InvoiceRepository(this._box);

  List<Invoice> getAllInvoices() {
    // Return sorted by date descending by default
    final invoices = _box.values.toList();
    invoices.sort((a, b) => b.date.compareTo(a.date));
    return invoices;
  }

  Future<void> addInvoice(Invoice invoice) async {
    await _box.put(invoice.id, invoice);
  }

  Future<void> deleteInvoice(String id) async {
    await _box.delete(id);
  }
  
  Future<void> updateInvoice(Invoice invoice) async {
    await invoice.save(); 
  }
}
