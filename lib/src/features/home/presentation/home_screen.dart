import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:invoice_generator/src/features/clients/presentation/clients_screen.dart';
import 'package:invoice_generator/src/features/home/presentation/widgets/dashboard_card.dart';
import 'package:invoice_generator/src/features/home/presentation/widgets/recent_invoices_list.dart';
import 'package:invoice_generator/src/features/invoice/presentation/invoices_screen.dart';
import 'package:invoice_generator/src/features/inventory/presentation/inventory_screen.dart';
import 'package:invoice_generator/src/features/invoice/presentation/create_invoice_screen.dart';
import 'package:invoice_generator/src/features/settings/presentation/settings_screen.dart';
import 'package:invoice_generator/src/features/settings/data/settings_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const InvoicesScreen(),
    const ClientsScreen(),
    const InventoryScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(IconlyLight.home),
              selectedIcon: Icon(IconlyBold.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(IconlyLight.document),
              selectedIcon: Icon(IconlyBold.document),
              label: 'Invoices',
            ),
            NavigationDestination(
              icon: Icon(IconlyLight.profile),
              selectedIcon: Icon(IconlyBold.profile),
              label: 'Clients',
            ),
            NavigationDestination(
              icon: Icon(IconlyLight.category),
              selectedIcon: Icon(IconlyBold.category),
              label: 'Inventory',
            ),
            NavigationDestination(
              icon: Icon(IconlyLight.setting),
              selectedIcon: Icon(IconlyBold.setting),
              label: 'Settings',
            ),
          ],
        ),
      ),
      floatingActionButton: _currentIndex == 0 || _currentIndex == 1
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateInvoiceScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add_rounded),
            )
          : null,
    );
  }
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profile = ref.watch(userProfileControllerProvider);
    final greeting = _getGreeting();
    final displayName = profile?.businessName ?? 'there';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            titleSpacing: 20,
            title: Text(
              '$greeting, $displayName',
              style: theme.appBarTheme.titleTextStyle,
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                child: Text(
                  DateFormat('MMM d').format(DateTime.now()),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const DashboardCard(),
                const Gap(28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Pending Invoices',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
                const Gap(12),
                const RecentInvoicesList(),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
