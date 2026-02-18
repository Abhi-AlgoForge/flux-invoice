import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:invoice_generator/src/core/constants/currencies.dart';
import 'package:invoice_generator/src/features/inventory/data/inventory_provider.dart';
import 'package:invoice_generator/src/features/inventory/domain/inventory_item.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventoryList = ref.watch(inventoryListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
      ),
      body: inventoryList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      IconlyLight.bag2,
                      size: 48,
                      color: theme.colorScheme.primary.withOpacity(0.5),
                    ),
                  ),
                  const Gap(16),
                  Text(
                    'No items yet',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Gap(6),
                  Text(
                    'Add products or services for quick reuse',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
                    ),
                  ),
                  const Gap(20),
                  TextButton.icon(
                    onPressed: () => _showItemDialog(context, ref),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add first item'),
                  ),
                ],
              ).animate().fade(duration: 400.ms).scale(begin: const Offset(0.95, 0.95)),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              itemCount: inventoryList.length,
              separatorBuilder: (_, __) => const Gap(10),
              itemBuilder: (context, index) {
                final item = inventoryList[index];
                return _InventoryItemTile(item: item)
                    .animate()
                    .fadeIn(duration: 300.ms, delay: (40 * index).ms)
                    .slideX(begin: 0.05, end: 0);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showItemDialog(context, ref),
        child: const Icon(Icons.add_rounded),
      ).animate().scale(delay: 400.ms, duration: 300.ms),
    );
  }

  void _showItemDialog(BuildContext context, WidgetRef ref,
      [InventoryItem? item]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _InventoryItemForm(existingItem: item),
    );
  }
}

class _InventoryItemTile extends ConsumerWidget {
  final InventoryItem item;

  const _InventoryItemTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444).withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFEF4444).withOpacity(0.3),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(IconlyBold.delete, color: Color(0xFFEF4444)),
            const Gap(4),
            Text(
              'Delete',
              style: TextStyle(
                color: const Color(0xFFEF4444),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Item?'),
            content: Text('Remove "${item.name}" from inventory?'),
            actions: [
              TextButton(
                child: const Text('Cancel'),
                onPressed: () => Navigator.pop(context, false),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                ),
                child: const Text('Delete'),
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        ref.read(inventoryListProvider.notifier).deleteItem(item.id);
      },
      child: InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) => _InventoryItemForm(existingItem: item),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outline.withOpacity(0.5),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  IconlyBold.bag2,
                  color: theme.colorScheme.primary,
                  size: 22,
                ),
              ),
              const Gap(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    if (item.description != null &&
                        item.description!.isNotEmpty) ...[
                      const Gap(2),
                      Text(
                        item.description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${currencySymbol(item.currency)}${item.price.toStringAsFixed(2)}',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const Gap(3),
                  Text(
                    'per ${item.unit}${item.currency != null ? ' · ${item.currency}' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const Gap(4),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant.withOpacity(0.4),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InventoryItemForm extends ConsumerStatefulWidget {
  final InventoryItem? existingItem;

  const _InventoryItemForm({this.existingItem});

  @override
  ConsumerState<_InventoryItemForm> createState() => _InventoryItemFormState();
}

class _InventoryItemFormState extends ConsumerState<_InventoryItemForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _unitCtrl;
  late TextEditingController _descCtrl;
  late String _selectedCurrency;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existingItem?.name);
    _priceCtrl =
        TextEditingController(text: widget.existingItem?.price.toString());
    _unitCtrl =
        TextEditingController(text: widget.existingItem?.unit ?? 'pcs');
    _descCtrl = TextEditingController(text: widget.existingItem?.description);
    _selectedCurrency = widget.existingItem?.currency ?? 'USD';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _unitCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final name = _nameCtrl.text;
      final price = double.parse(_priceCtrl.text);
      final unit = _unitCtrl.text;
      final desc = _descCtrl.text;

      if (widget.existingItem != null) {
        final item = widget.existingItem!;
        item.name = name;
        item.price = price;
        item.unit = unit;
        item.description = desc;
        item.currency = _selectedCurrency;
        ref.read(inventoryListProvider.notifier).updateItem(item);
      } else {
        final newItem = InventoryItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          price: price,
          unit: unit,
          description: desc,
          currency: _selectedCurrency,
        );
        ref.read(inventoryListProvider.notifier).addItem(newItem);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.existingItem != null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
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
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEditing ? 'Edit Item' : 'New Item',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const Gap(20),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Item Name',
                      prefixIcon: Icon(IconlyLight.bag),
                    ),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const Gap(14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _priceCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Price',
                            prefixIcon: Icon(IconlyLight.wallet),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ),
                      const Gap(14),
                      Expanded(
                        child: TextFormField(
                          controller: _unitCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Unit',
                            prefixIcon: Icon(IconlyLight.chart),
                          ),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  const Gap(14),
                  DropdownButtonFormField<String>(
                    value: _selectedCurrency,
                    decoration: const InputDecoration(
                      labelText: 'Currency',
                      prefixIcon: Icon(IconlyLight.wallet),
                    ),
                    items: kCurrencies
                        .map((c) => DropdownMenuItem(
                              value: c.code,
                              child:
                                  Text('${c.code} — ${c.name} (${c.symbol})'),
                            ))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedCurrency = v!),
                  ),
                  const Gap(14),
                  TextFormField(
                    controller: _descCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      prefixIcon: Icon(IconlyLight.infoSquare),
                    ),
                    maxLines: 2,
                  ),
                  const Gap(20),
                  ElevatedButton(
                    onPressed: _save,
                    child: Text(isEditing ? 'Save Changes' : 'Add Item'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
