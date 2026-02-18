import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:invoice_generator/src/core/constants/currencies.dart';
import 'package:invoice_generator/src/features/clients/data/client_provider.dart';
import 'package:invoice_generator/src/features/clients/domain/client.dart';

class ClientsScreen extends ConsumerWidget {
  const ClientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clients = ref.watch(clientListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Clients')),
      body: clients.isEmpty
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
                      IconlyLight.profile,
                      size: 48,
                      color: theme.colorScheme.primary.withOpacity(0.5),
                    ),
                  ),
                  const Gap(16),
                  Text(
                    'No clients yet',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Gap(6),
                  Text(
                    'Save client details for quick reuse',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
                    ),
                  ),
                  const Gap(20),
                  TextButton.icon(
                    onPressed: () => _showClientDialog(context, ref),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add first client'),
                  ),
                ],
              ).animate().fade(duration: 400.ms).scale(begin: const Offset(0.95, 0.95)),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              itemCount: clients.length,
              separatorBuilder: (_, __) => const Gap(10),
              itemBuilder: (context, index) {
                final client = clients[index];
                return _ClientTile(client: client)
                    .animate()
                    .fadeIn(duration: 300.ms, delay: (40 * index).ms)
                    .slideX(begin: 0.05, end: 0);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showClientDialog(context, ref),
        child: const Icon(Icons.add_rounded),
      ).animate().scale(delay: 400.ms, duration: 300.ms),
    );
  }

  void _showClientDialog(BuildContext context, WidgetRef ref, [Client? client]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ClientForm(existingClient: client),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _ClientTile extends ConsumerWidget {
  final Client client;

  const _ClientTile({required this.client});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Dismissible(
      key: ValueKey(client.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444).withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.3)),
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
            title: const Text('Delete Client?'),
            content: Text('Remove "${client.name}" from your client list?'),
            actions: [
              TextButton(
                child: const Text('Cancel'),
                onPressed: () => Navigator.pop(context, false),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: const Color(0xFFEF4444)),
                child: const Text('Delete'),
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        ref.read(clientListProvider.notifier).deleteClient(client.id);
      },
      child: InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) => _ClientForm(existingClient: client),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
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
                child: Center(
                  child: Text(
                    client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              const Gap(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.name,
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    if (client.email.isNotEmpty) ...[
                      const Gap(2),
                      Text(
                        client.email,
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
                  if (client.preferredCurrency != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        client.preferredCurrency!,
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (client.phone.isNotEmpty) ...[
                    const Gap(4),
                    Text(
                      client.phone,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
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

// ─────────────────────────────────────────────────────────────────────────────

class _ClientForm extends ConsumerStatefulWidget {
  final Client? existingClient;

  const _ClientForm({this.existingClient});

  @override
  ConsumerState<_ClientForm> createState() => _ClientFormState();
}

class _ClientFormState extends ConsumerState<_ClientForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;
  late String _selectedCurrency;

  @override
  void initState() {
    super.initState();
    final c = widget.existingClient;
    _nameCtrl = TextEditingController(text: c?.name);
    _emailCtrl = TextEditingController(text: c?.email);
    _phoneCtrl = TextEditingController(text: c?.phone);
    _addressCtrl = TextEditingController(text: c?.address);
    _selectedCurrency = c?.preferredCurrency ?? 'USD';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    if (widget.existingClient != null) {
      final c = widget.existingClient!;
      c.name = _nameCtrl.text.trim();
      c.email = _emailCtrl.text.trim();
      c.phone = _phoneCtrl.text.trim();
      c.address = _addressCtrl.text.trim();
      c.preferredCurrency = _selectedCurrency;
      ref.read(clientListProvider.notifier).updateClient(c);
    } else {
      ref.read(clientListProvider.notifier).addClient(Client(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        preferredCurrency: _selectedCurrency,
      ));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.existingClient != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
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
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEditing ? 'Edit Client' : 'New Client',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded,
                            color: theme.colorScheme.onSurfaceVariant),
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
                      labelText: 'Client Name *',
                      prefixIcon: Icon(IconlyLight.profile),
                    ),
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                  ),
                  const Gap(14),
                  TextFormField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(IconlyLight.message),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const Gap(14),
                  TextFormField(
                    controller: _phoneCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      prefixIcon: Icon(IconlyLight.call),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const Gap(14),
                  TextFormField(
                    controller: _addressCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      prefixIcon: Icon(IconlyLight.location),
                    ),
                    maxLines: 2,
                  ),
                  const Gap(14),
                  DropdownButtonFormField<String>(
                    value: _selectedCurrency,
                    decoration: const InputDecoration(
                      labelText: 'Preferred Currency',
                      prefixIcon: Icon(IconlyLight.wallet),
                    ),
                    items: kCurrencies
                        .map((c) => DropdownMenuItem(
                              value: c.code,
                              child: Text('${c.code} — ${c.name} (${c.symbol})'),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedCurrency = v!),
                  ),
                  const Gap(20),
                  ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: Text(isEditing ? 'Save Changes' : 'Add Client'),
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
