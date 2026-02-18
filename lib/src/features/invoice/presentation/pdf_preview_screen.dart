import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invoice_generator/src/core/services/pdf_generator_service.dart';
import 'package:invoice_generator/src/features/invoice/domain/invoice.dart';
import 'package:invoice_generator/src/features/settings/data/settings_provider.dart';
import 'package:printing/printing.dart';

class PdfPreviewScreen extends ConsumerWidget {
  final Invoice invoice;

  const PdfPreviewScreen({super.key, required this.invoice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final senderProfile = ref.watch(userProfileControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Invoice Preview')),
      body: PdfPreview(
        build: (format) => PdfGeneratorService().generateInvoice(invoice, senderProfile),
        canChangeOrientation: false,
        canDebug: false,
        actions: [
          // Custom actions if needed
        ],
      ),
    );
  }
}
