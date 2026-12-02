import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../state/app_state.dart';
import '../../marketplace/presentation/marketplace_page.dart';
import '../../orders/presentation/orders_page.dart';
import '../../payments/presentation/payments_page.dart';
import '../../traceability/presentation/traceability_page.dart';
import 'trade_page.dart';

/// Combined Commercial Buyer (B2B) Trade & Sourcing hub:
/// Tab 0 = Wholesale Marketplace, Tab 1 = Trade Intelligence Hub.
class BuyerTradeSourcingHub extends ConsumerWidget {
  const BuyerTradeSourcingHub({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(buyerTradeSourcingTabProvider);
    final isNarrow = MediaQuery.of(context).size.width < 720;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _BuyerSubTabHeader(
            title: 'Trade & Sourcing',
            subtitle: 'Wholesale Marketplace & B2B Trade Intelligence',
            tabs: const [
              (
                label: 'Wholesale Marketplace',
                icon: Icons.storefront_outlined,
              ),
              (
                label: 'Trade Intelligence Hub',
                icon: Icons.analytics_outlined,
              ),
            ],
            activeIndex: activeTab,
            isNarrow: isNarrow,
            onSelect: (idx) =>
                ref.read(buyerTradeSourcingTabProvider.notifier).state = idx,
          ),
          Expanded(
            child: activeTab == 0
                ? const MarketplacePage(embeddedInHub: true)
                : const TradePage(),
          ),
        ],
      ),
    );
  }
}

/// Combined Commercial Buyer (B2B) Orders & Escrow hub:
/// Tab 0 = Order Operations, Tab 1 = Escrow Status, Tab 2 = EUDR Batch Traceability.
class BuyerOrdersEscrowHub extends ConsumerWidget {
  const BuyerOrdersEscrowHub({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(buyerOrdersEscrowTabProvider);
    final isNarrow = MediaQuery.of(context).size.width < 720;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _BuyerSubTabHeader(
            title: 'Orders & Escrow',
            subtitle:
                'Order Operations, Commercial Escrow Custody & EUDR Traceability',
            tabs: const [
              (
                label: 'Order Operations',
                icon: Icons.receipt_long_outlined,
              ),
              (
                label: 'Escrow Status',
                icon: Icons.account_balance_wallet_outlined,
              ),
              (
                label: 'EUDR Batch Traceability',
                icon: Icons.verified_user_outlined,
              ),
            ],
            activeIndex: activeTab,
            isNarrow: isNarrow,
            onSelect: (idx) =>
                ref.read(buyerOrdersEscrowTabProvider.notifier).state = idx,
          ),
          Expanded(
            child: activeTab == 0
                ? const OrdersPage()
                : (activeTab == 1
                    ? const PaymentsPage()
                    : const TraceabilityPage()),
          ),
        ],
      ),
    );
  }
}

class _BuyerSubTabHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<({String label, IconData icon})> tabs;
  final int activeIndex;
  final bool isNarrow;
  final ValueChanged<int> onSelect;

  const _BuyerSubTabHeader({
    required this.title,
    required this.subtitle,
    required this.tabs,
    required this.activeIndex,
    required this.isNarrow,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 14 : 24,
        vertical: 10,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Align(
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: double.infinity),
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 0; i < tabs.length; i++) ...[
                        if (i > 0) const SizedBox(width: 4),
                        _SubTabPill(
                          label: tabs[i].label,
                          icon: tabs[i].icon,
                          selected: activeIndex == i,
                          onTap: () => onSelect(i),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubTabPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SubTabPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected
                  ? const Color(0xFF16A34A)
                  : const Color(0xFF64748B),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
