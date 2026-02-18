import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:invoice_generator/src/core/constants/currencies.dart';
import 'package:invoice_generator/src/core/providers/currency_provider.dart';
import 'package:invoice_generator/src/core/theme/app_theme.dart';
import 'package:invoice_generator/src/features/settings/data/settings_provider.dart';
import '../../../invoice/data/invoice_provider.dart';

class DashboardCard extends ConsumerWidget {
  const DashboardCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoices = ref.watch(invoiceListProvider);
    final profile = ref.watch(userProfileControllerProvider);
    final ratesAsync = ref.watch(latestRatesProvider);
    final rates = ratesAsync.valueOrNull;

    final defaultCurrency = profile?.defaultCurrency ?? 'USD';
    final symbol = currencySymbol(defaultCurrency);

    // Convert all invoice totals to defaultCurrency using stored rate snapshots
    double totalAmount = 0.0;
    for (final inv in invoices) {
      final invCurrency = inv.currency ?? 'USD';
      final snapshot = inv.exchangeRates ?? rates;
      if (snapshot == null || invCurrency == defaultCurrency) {
        totalAmount += inv.totalAmount;
      } else {
        totalAmount += convertCurrency(
          amount: inv.totalAmount,
          fromCode: invCurrency,
          toCode: defaultCurrency,
          rates: snapshot,
        );
      }
    }

    final paidCount = invoices.where((i) => i.isPaid).length;
    final pendingCount = invoices.where((i) => !i.isPaid).length;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final gradientColors = isDark
        ? [const Color(0xFF1E3A5F), const Color(0xFF1E293B)]
        : [AppTheme.primaryBlue, const Color(0xFF1D4ED8)];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withOpacity(isDark ? 0.15 : 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Revenue ($defaultCurrency)',
                style: GoogleFonts.outfit(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${invoices.length} total',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const Gap(8),
          Text(
'$symbol\u2009${totalAmount.toStringAsFixed(2)}',
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const Gap(24),
          Container(
            height: 1,
            color: Colors.white.withOpacity(0.15),
          ),
          const Gap(20),
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: 'Paid',
                  value: '$paidCount',
                  icon: Icons.check_circle_outline_rounded,
                  accentColor: const Color(0xFF34D399),
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withOpacity(0.15),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: _StatItem(
                    label: 'Pending',
                    value: '$pendingCount',
                    icon: Icons.schedule_rounded,
                    accentColor: const Color(0xFFFBBF24),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: accentColor, size: 18),
        ),
        const Gap(12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.outfit(
                color: Colors.white60,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
