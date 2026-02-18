import 'package:hive/hive.dart';

part 'invoice.g.dart';

@HiveType(typeId: 2)
class InvoiceItem extends HiveObject {
  @HiveField(0)
  String description;

  @HiveField(1)
  double quantity;

  @HiveField(2)
  double price;

  @HiveField(3)
  double total;

  InvoiceItem({
    required this.description,
    required this.quantity,
    required this.price,
    required this.total,
  });
}

@HiveType(typeId: 3)
class Invoice extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  String senderName;

  @HiveField(3)
  String receiverName;

  @HiveField(4)
  String receiverEmail;

  @HiveField(5)
  List<InvoiceItem> items;

  @HiveField(6)
  double totalAmount;

  @HiveField(7)
  bool isPaid;

  @HiveField(8)
  String receiverPhone;

  @HiveField(9)
  String receiverAddress;

  @HiveField(10)
  String? currency;

  @HiveField(11)
  Map<String, double>? exchangeRates;

  Invoice({
    required this.id,
    required this.date,
    required this.senderName,
    required this.receiverName,
    required this.receiverEmail,
    required this.items,
    required this.totalAmount,
    this.isPaid = false,
    this.receiverPhone = '',
    this.receiverAddress = '',
    this.currency,
    this.exchangeRates,
  });
}
