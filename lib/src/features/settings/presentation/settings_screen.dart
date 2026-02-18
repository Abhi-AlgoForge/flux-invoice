import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:invoice_generator/src/core/constants/currencies.dart';
import 'package:invoice_generator/src/core/theme/theme_provider.dart';
import 'package:invoice_generator/src/features/settings/data/settings_provider.dart';
import 'package:invoice_generator/src/features/settings/domain/user_profile.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  String _selectedCurrency = 'USD';

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    final profile = ref.read(userProfileControllerProvider);
    if (profile != null) {
      _businessNameCtrl.text = profile.businessName;
      _emailCtrl.text = profile.email;
      _phoneCtrl.text = profile.phone;
      _addressCtrl.text = profile.address;
      _selectedCurrency = profile.defaultCurrency ?? 'USD';
    } else {
      _isEditing = true;
    }
  }

  @override
  void dispose() {
    _businessNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final profile = UserProfile(
        businessName: _businessNameCtrl.text,
        email: _emailCtrl.text,
        phone: _phoneCtrl.text,
        address: _addressCtrl.text,
        defaultCurrency: _selectedCurrency,
      );

      await ref
          .read(userProfileControllerProvider.notifier)
          .saveProfile(profile);

      if (mounted) {
        setState(() {
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved successfully')),
        );
      }
    }
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    ref.listen(userProfileControllerProvider, (prev, next) {
      if (!_isEditing && next != null) {
        _businessNameCtrl.text = next.businessName;
        _emailCtrl.text = next.email;
        _phoneCtrl.text = next.phone;
        _addressCtrl.text = next.address;
        setState(() => _selectedCurrency = next.defaultCurrency ?? 'USD');
      }
    });

    final businessName = _businessNameCtrl.text;
    final initials = businessName.isNotEmpty ? _getInitials(businessName) : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          if (_isEditing)
            TextButton(
              onPressed: _saveProfile,
              child: const Text('Save'),
            )
          else
            IconButton(
              icon: const Icon(IconlyLight.edit),
              onPressed: () => setState(() => _isEditing = true),
              tooltip: 'Edit profile',
            ),
          const Gap(8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile avatar header
              _ProfileHeader(
                initials: initials,
                businessName: businessName,
                email: _emailCtrl.text,
                isEditing: _isEditing,
                theme: theme,
              ),
              const Gap(24),

              // Section: Business Profile
              _SectionLabel(label: 'Business Profile', theme: theme),
              const Gap(12),
              TextFormField(
                controller: _businessNameCtrl,
                enabled: _isEditing,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Business Name',
                  prefixIcon: Icon(IconlyLight.work),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const Gap(14),
              TextFormField(
                controller: _emailCtrl,
                enabled: _isEditing,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(IconlyLight.message),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const Gap(14),
              TextFormField(
                controller: _phoneCtrl,
                enabled: _isEditing,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  prefixIcon: Icon(IconlyLight.call),
                ),
                keyboardType: TextInputType.phone,
              ),
              const Gap(14),
              TextFormField(
                controller: _addressCtrl,
                enabled: _isEditing,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(IconlyLight.location),
                ),
                maxLines: 3,
              ),

              const Gap(28),

              // Section: App Settings
              _SectionLabel(label: 'Preferences', theme: theme),
              const Gap(12),
              _SettingsTile(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isDark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    const Gap(14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dark Mode',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            themeMode == ThemeMode.system
                                ? 'Following system'
                                : isDark
                                    ? 'Enabled'
                                    : 'Disabled',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: isDark,
                      onChanged: (val) {
                        ref.read(themeModeProvider.notifier).setMode(
                              val ? ThemeMode.dark : ThemeMode.light,
                            );
                      },
                    ),
                  ],
                ),
              ),

              const Gap(12),
              _SettingsTile(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        IconlyLight.wallet,
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    const Gap(14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Default Currency',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            '${_selectedCurrency} — ${kCurrencies.firstWhere((c) => c.code == _selectedCurrency, orElse: () => kCurrencies.first).name}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DropdownButton<String>(
                      value: _selectedCurrency,
                      underline: const SizedBox.shrink(),
                      isDense: true,
                      items: kCurrencies
                          .map((c) => DropdownMenuItem(
                                value: c.code,
                                child: Text('${c.code} (${c.symbol})'),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _selectedCurrency = v);
                          // Save immediately so it persists without requiring edit mode
                          final current = ref.read(userProfileControllerProvider);
                          if (current != null) {
                            ref.read(userProfileControllerProvider.notifier).saveProfile(
                              UserProfile(
                                businessName: current.businessName,
                                email: current.email,
                                phone: current.phone,
                                address: current.address,
                                logoPath: current.logoPath,
                                defaultCurrency: v,
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),

              const Gap(28),

              // Section: About
              _SectionLabel(label: 'About', theme: theme),
              const Gap(12),
              _SettingsTile(
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'FluxInvoice',
                    applicationVersion: '1.0.0',
                    children: [
                      const Text(
                          'A simple and modern tool to create and manage invoices.'),
                    ],
                  );
                },
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        IconlyLight.infoSquare,
                        color: theme.colorScheme.secondary,
                        size: 20,
                      ),
                    ),
                    const Gap(14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'About',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            'FluxInvoice v1.0.0',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String? initials;
  final String businessName;
  final String email;
  final bool isEditing;
  final ThemeData theme;

  const _ProfileHeader({
    required this.initials,
    required this.businessName,
    required this.email,
    required this.isEditing,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withOpacity(0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                initials ?? '?',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const Gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  businessName.isNotEmpty ? businessName : 'Your Business',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Gap(3),
                Text(
                  email.isNotEmpty ? email : 'No email set',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (isEditing)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Editing',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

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

class _SettingsTile extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _SettingsTile({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: theme.colorScheme.outline.withOpacity(0.5),
          ),
        ),
        child: child,
      ),
    );
  }
}
