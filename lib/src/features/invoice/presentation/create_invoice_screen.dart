import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:invoice_generator/src/core/constants/currencies.dart';
import 'package:invoice_generator/src/core/providers/currency_provider.dart';
import 'package:invoice_generator/src/features/clients/data/client_provider.dart';
import 'package:invoice_generator/src/features/clients/domain/client.dart';
import 'package:invoice_generator/src/features/inventory/data/inventory_provider.dart';
import 'package:invoice_generator/src/features/inventory/domain/inventory_item.dart';
import 'package:invoice_generator/src/features/invoice/data/invoice_provider.dart';
import 'package:invoice_generator/src/features/invoice/domain/invoice.dart';
import 'package:invoice_generator/src/features/settings/data/settings_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:invoice_generator/src/features/invoice/presentation/pdf_preview_screen.dart';

class CreateInvoiceScreen extends ConsumerStatefulWidget {
  final Invoice? invoice;

  const CreateInvoiceScreen({super.key, this.invoice});

  @override
  ConsumerState<CreateInvoiceScreen> createState() =>
      _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends ConsumerState<CreateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clientNameCtrl = TextEditingController();
  final _clientEmailCtrl = TextEditingController();
  final _clientPhoneCtrl = TextEditingController();
  final _clientAddressCtrl = TextEditingController();
  final List<InvoiceItem> _items = [];
  String _invoiceCurrency = 'USD';

  bool get _isEditing => widget.invoice != null;

  @override
  void initState() {
    super.initState();
    final inv = widget.invoice;
    if (inv != null) {
      _clientNameCtrl.text = inv.receiverName;
      _clientEmailCtrl.text = inv.receiverEmail;
      _clientPhoneCtrl.text = inv.receiverPhone;
      _clientAddressCtrl.text = inv.receiverAddress;
      _invoiceCurrency = inv.currency ?? 'USD';
      _items.addAll(inv.items.map((i) => InvoiceItem(
            description: i.description,
            quantity: i.quantity,
            price: i.price,
            total: i.total,
          )));
    } else {
      final profile = ref.read(userProfileControllerProvider);
      _invoiceCurrency = profile?.defaultCurrency ?? 'USD';
    }
  }

  @override
  void dispose() {
    _clientNameCtrl.dispose();
    _clientEmailCtrl.dispose();
    _clientPhoneCtrl.dispose();
    _clientAddressCtrl.dispose();
    super.dispose();
  }

  double get _totalAmount => _items.fold(0.0, (sum, item) => sum + item.total);

  void _removeItem(int index) => setState(() => _items.removeAt(index));

  void _addItem(InvoiceItem item) => setState(() => _items.add(item));

  void _selectClient(Client client) {
    setState(() {
      _clientNameCtrl.text = client.name;
      _clientEmailCtrl.text = client.email;
      _clientPhoneCtrl.text = client.phone;
      _clientAddressCtrl.text = client.address;
      if (!_isEditing && client.preferredCurrency != null) {
        _invoiceCurrency = client.preferredCurrency!;
      }
    });
  }

  void _previewInvoice() async {
    if (!_formKey.currentState!.validate()) return;

    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item')),
      );
      return;
    }

    // Fetch exchange rate snapshot (non-blocking — proceed even if unavailable)
    Map<String, double>? ratesSnapshot;
    try {
      ratesSnapshot = await ref.read(currencyServiceProvider).getRates();
    } catch (_) {}

    Invoice invoice;

    if (_isEditing) {
      final existing = widget.invoice!;
      existing.receiverName = _clientNameCtrl.text.trim();
      existing.receiverEmail = _clientEmailCtrl.text.trim();
      existing.receiverPhone = _clientPhoneCtrl.text.trim();
      existing.receiverAddress = _clientAddressCtrl.text.trim();
      existing.items = _items;
      existing.totalAmount = _totalAmount;
      existing.currency = _invoiceCurrency;
      existing.exchangeRates = ratesSnapshot;
      await ref.read(invoiceListProvider.notifier).updateInvoice(existing);
      invoice = existing;
    } else {
      final senderProfile = ref.read(userProfileControllerProvider);
      if (senderProfile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please set up your profile in Settings first')),
        );
        return;
      }
      invoice = Invoice(
        id: const Uuid().v4(),
        date: DateTime.now(),
        senderName: senderProfile.businessName,
        receiverName: _clientNameCtrl.text.trim(),
        receiverEmail: _clientEmailCtrl.text.trim(),
        receiverPhone: _clientPhoneCtrl.text.trim(),
        receiverAddress: _clientAddressCtrl.text.trim(),
        items: _items,
        totalAmount: _totalAmount,
        currency: _invoiceCurrency,
        exchangeRates: ratesSnapshot,
      );
      await ref.read(invoiceListProvider.notifier).addInvoice(invoice);

      // Offer to save new client if not already in the list
      if (mounted) {
        final existingClients = ref.read(clientListProvider);
        final clientName = _clientNameCtrl.text.trim();
        final alreadySaved = existingClients.any(
          (c) => c.name.trim().toLowerCase() == clientName.toLowerCase(),
        );
        if (!alreadySaved) {
          await _offerSaveClient(clientName);
        }
      }
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => PdfPreviewScreen(invoice: invoice)),
      );
    }
  }

  Future<void> _offerSaveClient(String name) async {
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Client?'),
        content: Text(
          'Would you like to save "$name" to your clients list for quick access next time?',
        ),
        actions: [
          TextButton(
            child: const Text('Not now'),
            onPressed: () => Navigator.pop(context, false),
          ),
          FilledButton(
            child: const Text('Save Client'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (save == true && mounted) {
      await ref.read(clientListProvider.notifier).addClient(Client(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        email: _clientEmailCtrl.text.trim(),
        phone: _clientPhoneCtrl.text.trim(),
        address: _clientAddressCtrl.text.trim(),
        preferredCurrency: _invoiceCurrency,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final symbol = currencySymbol(_invoiceCurrency);
    final clients = ref.watch(clientListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Invoice' : 'New Invoice'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            // ── Invoice Currency ──────────────────────────────────
            _SectionLabel(label: 'Invoice Currency', theme: theme),
            const Gap(10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.outline),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _invoiceCurrency,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  items: kCurrencies
                      .map((c) => DropdownMenuItem(
                            value: c.code,
                            child: Text(
                              '${c.code} — ${c.name}  (${c.symbol})',
                              style: GoogleFonts.outfit(fontSize: 14),
                            ),
                          ))
                      .toList(),
                  onChanged: _isEditing
                      ? null
                      : (v) => setState(() => _invoiceCurrency = v!),
                ),
              ),
            ),

            const Gap(24),

            // ── Client Details ──────────────────────────────────
            _SectionLabel(label: 'Client Details', theme: theme),
            const Gap(12),
            // Client name with autocomplete from saved clients
            Autocomplete<Client>(
              optionsBuilder: (textEditingValue) {
                final query = textEditingValue.text.trim().toLowerCase();
                if (query.isEmpty) return const Iterable.empty();
                return clients.where(
                  (c) => c.name.toLowerCase().contains(query),
                );
              },
              displayStringForOption: (c) => c.name,
              onSelected: (c) => _selectClient(c),
              fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                // Keep our controller in sync with the autocomplete controller
                controller.text = _clientNameCtrl.text;
                controller.selection = TextSelection.collapsed(
                  offset: controller.text.length,
                );
                controller.addListener(() {
                  _clientNameCtrl.text = controller.text;
                });
                return TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    labelText: 'Client Name *',
                    prefixIcon: Icon(IconlyLight.profile),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (_) => _clientNameCtrl.text.trim().isEmpty
                      ? 'Client name is required'
                      : null,
                );
              },
              optionsViewBuilder: (context, onSelected, options) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 200, maxWidth: 400),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: options.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: theme.colorScheme.outline.withOpacity(0.2),
                        ),
                        itemBuilder: (context, index) {
                          final client = options.elementAt(index);
                          return InkWell(
                            onTap: () => onSelected(client),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        client.name[0].toUpperCase(),
                                        style: GoogleFonts.outfit(
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Gap(12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          client.name,
                                          style: GoogleFonts.outfit(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                        if (client.email.isNotEmpty)
                                          Text(
                                            client.email,
                                            style:
                                                theme.textTheme.bodySmall,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (client.preferredCurrency != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary
                                            .withOpacity(0.08),
                                        borderRadius:
                                            BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        client.preferredCurrency!,
                                        style: TextStyle(
                                          color: theme.colorScheme.primary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
            const Gap(12),
            TextFormField(
              controller: _clientEmailCtrl,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(IconlyLight.message),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const Gap(12),
            TextFormField(
              controller: _clientPhoneCtrl,
              decoration: const InputDecoration(
                labelText: 'Phone',
                prefixIcon: Icon(IconlyLight.call),
              ),
              keyboardType: TextInputType.phone,
            ),
            const Gap(12),
            TextFormField(
              controller: _clientAddressCtrl,
              decoration: const InputDecoration(
                labelText: 'Address',
                prefixIcon: Icon(IconlyLight.location),
              ),
              maxLines: 2,
            ),

            const Gap(28),

            // ── Items ────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _SectionLabel(label: 'Items', theme: theme),
                TextButton.icon(
                  onPressed: () => _showAddItemSheet(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Item'),
                ),
              ],
            ),
            const Gap(8),

            if (_items.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 28),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outline.withOpacity(0.4),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      IconlyLight.bag2,
                      size: 30,
                      color: theme.colorScheme.onSurfaceVariant
                          .withOpacity(0.35),
                    ),
                    const Gap(8),
                    Text(
                      'No items added yet',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant
                            .withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...List.generate(_items.length, (index) {
                final item = _items[index];
                return _ItemRow(
                  item: item,
                  symbol: symbol,
                  onRemove: () => _removeItem(index),
                  theme: theme,
                );
              }),

            const Gap(20),

            // ── Total ────────────────────────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Amount',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    '$symbol${_totalAmount.toStringAsFixed(2)}',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: theme.colorScheme.primary,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),

            const Gap(20),

            ElevatedButton.icon(
              onPressed: _previewInvoice,
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: const Text('Preview Invoice'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddItemSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AddItemSheet(
        onAdd: _addItem,
        invoiceCurrency: _invoiceCurrency,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _ItemRow extends StatelessWidget {
  final InvoiceItem item;
  final String symbol;
  final VoidCallback onRemove;
  final ThemeData theme;

  const _ItemRow(
      {required this.item,
      required this.symbol,
      required this.onRemove,
      required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.description,
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const Gap(2),
                Text(
                  '${item.quantity.toStringAsFixed(0)} × $symbol${item.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$symbol${item.total.toStringAsFixed(2)}',
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: theme.colorScheme.primary,
            ),
          ),
          const Gap(4),
          IconButton(
            icon: const Icon(Icons.close_rounded,
                color: Color(0xFFEF4444), size: 18),
            onPressed: onRemove,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const Gap(4),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  final ThemeData theme;

  const _SectionLabel({required this.label, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: GoogleFonts.outfit(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.onSurfaceVariant,
        letterSpacing: 1.2,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _AddItemSheet extends ConsumerStatefulWidget {
  final Function(InvoiceItem) onAdd;
  final String invoiceCurrency;

  const _AddItemSheet({required this.onAdd, required this.invoiceCurrency});

  @override
  ConsumerState<_AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends ConsumerState<_AddItemSheet> {
  final _searchCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _priceCtrl = TextEditingController();

  InventoryItem? _selectedItem;
  String _searchQuery = '';
  String? _conversionNote;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      setState(() {
        _searchQuery = _searchCtrl.text.toLowerCase();
        if (_selectedItem != null &&
            _searchCtrl.text != _selectedItem!.name) {
          _selectedItem = null;
          _conversionNote = null;
        }
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectInventoryItem(InventoryItem item) async {
    // Null currency → assume USD (matches what inventory displays by default)
    final itemCurrency = item.currency ?? 'USD';
    double displayPrice = item.price;
    String? note;

    if (itemCurrency != widget.invoiceCurrency) {
      try {
        final rates = await ref.read(latestRatesProvider.future);
        // Only convert if both currencies are in the rates map
        if (rates.containsKey(itemCurrency) && rates.containsKey(widget.invoiceCurrency)) {
          displayPrice = convertCurrency(
            amount: item.price,
            fromCode: itemCurrency,
            toCode: widget.invoiceCurrency,
            rates: rates,
          );
          note =
              'Converted from ${currencySymbol(itemCurrency)}${item.price.toStringAsFixed(2)} $itemCurrency';
        } else {
          note = 'Rates unavailable — enter price in ${widget.invoiceCurrency} manually';
        }
      } catch (_) {
        note = 'Rates unavailable — enter price in ${widget.invoiceCurrency} manually';
      }
    }

    setState(() {
      _selectedItem = item;
      _searchCtrl.text = item.name;
      _priceCtrl.text = displayPrice.toStringAsFixed(2);
      _searchQuery = '';
      _conversionNote = note;
    });
  }

  void _submit() async {
    final desc = _searchCtrl.text.trim();
    final qty = double.tryParse(_qtyCtrl.text) ?? 1;
    final price = double.tryParse(_priceCtrl.text) ?? 0;

    if (desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an item description')),
      );
      return;
    }
    if (price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid price')),
      );
      return;
    }

    if (_selectedItem == null) {
      final newInventoryItem = InventoryItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: desc,
        price: price,
        unit: 'pcs',
        currency: widget.invoiceCurrency,
      );
      await ref
          .read(inventoryListProvider.notifier)
          .addItem(newInventoryItem);
    }

    widget.onAdd(InvoiceItem(
      description: desc,
      quantity: qty,
      price: price,
      total: qty * price,
    ));

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final inventory = ref.watch(inventoryListProvider);
    final theme = Theme.of(context);
    final invSymbol = currencySymbol(widget.invoiceCurrency);

    final suggestions = _searchQuery.isEmpty
        ? <InventoryItem>[]
        : inventory
            .where((i) => i.name.toLowerCase().contains(_searchQuery))
            .toList();

    final showSuggestions = suggestions.isNotEmpty && _selectedItem == null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Add Item',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color:
                                theme.colorScheme.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.invoiceCurrency,
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Gap(8),
                        IconButton(
                          icon: Icon(Icons.close_rounded,
                              color: theme.colorScheme.onSurfaceVariant),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ],
                ),
                const Gap(16),

                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    labelText: _selectedItem != null
                        ? 'Item'
                        : 'Search inventory or type description',
                    prefixIcon: const Icon(IconlyLight.search),
                    suffixIcon: _selectedItem != null
                        ? Container(
                            margin: const EdgeInsets.all(6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'from inventory',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),

                if (showSuggestions) ...[
                  const Gap(4),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 160),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outline.withOpacity(0.5),
                      ),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: suggestions.length,
                      itemBuilder: (context, index) {
                        final item = suggestions[index];
                        final itemCurrency = item.currency ?? 'USD';
                        final itemSymbol = currencySymbol(itemCurrency);
                        return InkWell(
                          onTap: () => _selectInventoryItem(item),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            child: Row(
                              children: [
                                Icon(
                                  IconlyBold.bag2,
                                  size: 16,
                                  color: theme.colorScheme.primary
                                      .withOpacity(0.6),
                                ),
                                const Gap(10),
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: GoogleFonts.outfit(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Text(
                                  '$itemSymbol${item.price.toStringAsFixed(2)}',
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                if (itemCurrency != widget.invoiceCurrency) ...[
                                  const Gap(4),
                                  Text(
                                    itemCurrency,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                const Gap(12),

                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _qtyCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                          prefixIcon: Icon(IconlyLight.chart),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: TextField(
                        controller: _priceCtrl,
                        decoration: InputDecoration(
                          labelText: 'Unit Price ($invSymbol)',
                          prefixIcon: const Icon(IconlyLight.wallet),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),

                if (_conversionNote != null) ...[
                  const Gap(6),
                  Row(
                    children: [
                      Icon(
                        Icons.swap_horiz_rounded,
                        size: 14,
                        color: theme.colorScheme.primary.withOpacity(0.7),
                      ),
                      const Gap(6),
                      Expanded(
                        child: Text(
                          _conversionNote!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary.withOpacity(0.8),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else if (_selectedItem == null &&
                    _searchCtrl.text.isNotEmpty) ...[
                  const Gap(8),
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant
                            .withOpacity(0.6),
                      ),
                      const Gap(6),
                      Text(
                        'New items are auto-saved to your inventory',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant
                              .withOpacity(0.6),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],

                const Gap(20),

                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('Add to Invoice'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
