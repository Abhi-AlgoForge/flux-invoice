import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:invoice_generator/src/core/constants/currencies.dart';
import 'package:invoice_generator/src/features/invoice/domain/invoice.dart';
import 'package:invoice_generator/src/features/settings/domain/user_profile.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfGeneratorService {
  Future<Uint8List> generateInvoice(Invoice invoice, UserProfile? senderProfile) async {
    // Noto Sans covers all major currency symbols (₹, ₩, ¥, €, £, etc.)
    final baseFont = await PdfGoogleFonts.notoSansRegular();
    final boldFont = await PdfGoogleFonts.notoSansBold();

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: baseFont,
        bold: boldFont,
      ),
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(invoice, senderProfile),
              pw.SizedBox(height: 24),
              _buildReceiverInfo(invoice),
              pw.SizedBox(height: 24),
              _buildItemsTable(invoice),
              pw.SizedBox(height: 24),
              _buildTotal(invoice),
              pw.Spacer(),
              _buildFooter(senderProfile),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildHeader(Invoice invoice, UserProfile? senderProfile) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('INVOICE', style: pw.TextStyle(fontSize: 32, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
            pw.SizedBox(height: 4),
            pw.Text('#${invoice.id.substring(0, 8).toUpperCase()}', style: const pw.TextStyle(fontSize: 12)),
            pw.Text('Date: ${DateFormat('yyyy-MM-dd').format(invoice.date)}', style: const pw.TextStyle(fontSize: 12)),
          ],
        ),
        if (senderProfile != null)
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(senderProfile.businessName, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.Text(senderProfile.email, style: const pw.TextStyle(fontSize: 10)),
              pw.Text(senderProfile.phone, style: const pw.TextStyle(fontSize: 10)),
              pw.Text(senderProfile.address, style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
      ],
    );
  }

  pw.Widget _buildReceiverInfo(Invoice invoice) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Bill To:', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
        pw.Text(invoice.receiverName, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        if (invoice.receiverEmail.isNotEmpty)
          pw.Text(invoice.receiverEmail, style: const pw.TextStyle(fontSize: 12)),
      ],
    );
  }

  pw.Widget _buildItemsTable(Invoice invoice) {
    final sym = currencySymbol(invoice.currency);
    return pw.Table(
      border: pw.TableBorder(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5)),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey100),
          children: [
            pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Description', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
            pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Qty', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
            pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Price (${invoice.currency ?? 'USD'})', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
            pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
          ],
        ),
        ...invoice.items.map((item) {
          return pw.TableRow(
            children: [
              pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(item.description)),
              pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(item.quantity.toString())),
              pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('$sym${item.price.toStringAsFixed(2)}')),
              pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('$sym${item.total.toStringAsFixed(2)}')),
            ],
          );
        }).toList(),
      ],
    );
  }

  pw.Widget _buildTotal(Invoice invoice) {
    final sym = currencySymbol(invoice.currency);
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('Total: $sym${invoice.totalAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildFooter(UserProfile? senderProfile) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Divider(color: PdfColors.grey300),
        pw.SizedBox(height: 8),
        pw.Text('Thank you for doing business with us!', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }
}
