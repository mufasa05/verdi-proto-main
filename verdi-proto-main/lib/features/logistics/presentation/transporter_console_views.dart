import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../state/app_state.dart';
import '../../../state/platform_data_state.dart';
import '../data/agri_logistics_models.dart';
import '../state/agri_logistics_state.dart';

/// Shared clean light-theme Transporter Hub supporting two tabs:
/// 0 = Find Loads, 1 = My Trips & Fleet
class TransporterConsoleTabsView extends ConsumerWidget {
  const TransporterConsoleTabsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(transporterHubTabProvider);
    final isNarrow = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Compact sub-switcher banner on tablet/mobile or clear context strip on desktop
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: isNarrow ? 14 : 24,
                vertical: 12,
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
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              activeTab == 0
                                  ? Icons.local_shipping_outlined
                                  : Icons.route_rounded,
                              color: const Color(0xFF16A34A),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activeTab == 0 ? 'Find Loads' : 'My Trips & Fleet',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                activeTab == 0
                                    ? 'Crop pickup loads, corridor rates, and 1-tap booking'
                                    : 'Waybills, cold-chain logs, pre-trip checks, trucks & wallet payouts',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _tabSwitchPill(
                              label: 'Find Loads',
                              icon: Icons.search_rounded,
                              selected: activeTab == 0,
                              onTap: () => ref
                                  .read(transporterHubTabProvider.notifier)
                                  .state = 0,
                            ),
                            const SizedBox(width: 4),
                            _tabSwitchPill(
                              label: 'My Trips & Fleet',
                              icon: Icons.assignment_turned_in_outlined,
                              selected: activeTab == 1,
                              onTap: () => ref
                                  .read(transporterHubTabProvider.notifier)
                                  .state = 1,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: activeTab == 0
                  ? const _FindLoadsTab()
                  : const _MyTripsAndFleetTab(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabSwitchPill({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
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

// ─────────────────────────────────────────────────────────────────────────────
// TAB 1: FIND LOADS (Dedicated Crop Load Board)
// ─────────────────────────────────────────────────────────────────────────────

class _LoadBoardItem {
  final String id;
  final String cropName;
  final String cropCategory;
  final String corridorTag;
  final String title;
  final String origin;
  final String destination;
  final double distanceKm;
  final double totalPayout;
  final String deadline;
  final String cargoSummary;
  final bool needsCooling;
  final String shipperName;
  final String escrowNote;
  final TransportOrder? sourceOrder;

  const _LoadBoardItem({
    required this.id,
    required this.cropName,
    required this.cropCategory,
    required this.corridorTag,
    required this.title,
    required this.origin,
    required this.destination,
    required this.distanceKm,
    required this.totalPayout,
    required this.deadline,
    required this.cargoSummary,
    required this.needsCooling,
    required this.shipperName,
    required this.escrowNote,
    this.sourceOrder,
  });

  double get ratePerKm => distanceKm > 0 ? totalPayout / distanceKm : 0.0;
}

class _FindLoadsTab extends ConsumerStatefulWidget {
  const _FindLoadsTab();

  @override
  ConsumerState<_FindLoadsTab> createState() => _FindLoadsTabState();
}

class _FindLoadsTabState extends ConsumerState<_FindLoadsTab> {
  String _selectedCrop = 'All Crops';
  String _selectedCorridor = 'All Corridors';
  final Set<String> _acceptedBoardIds = {};

  static const _cropFilters = [
    'All Crops',
    'Tomatoes',
    'Maize',
    'Wheat',
    'Vegetables',
    'Soybeans',
  ];

  static const _corridorFilters = [
    'All Corridors',
    'Chiredzi - Harare',
    'Mvurwi - Bulawayo',
    'Harare Metro',
    'Marondera - Harare',
  ];

  List<_LoadBoardItem> _buildAvailableLoads(
    AgriLogisticsState logisticsState,
    bool isDemo,
  ) {
    final List<_LoadBoardItem> items = [];

    // Live / Open marketplace transport orders from AgriLogisticsNotifier
    for (final order in logisticsState.openMarketplaceOrders) {
      final tonnes = order.totalWeightKg >= 1000
          ? '${(order.totalWeightKg / 1000).toStringAsFixed(1)}T'
          : '${order.totalWeightKg.toStringAsFixed(0)} kg';
      final isShort = order.tier == LogisticsTier.shortTrip;
      final distKm = isShort ? 38.0 : 95.0;
      items.add(
        _LoadBoardItem(
          id: order.id,
          cropName: order.commodity,
          cropCategory: _inferCropCategory(order.commodity),
          corridorTag: isShort ? 'Harare Metro' : 'Marondera - Harare',
          title: '$tonnes ${order.commodity}',
          origin: order.originAddress,
          destination: order.destinationAddress,
          distanceKm: distKm,
          totalPayout: order.quotedPrice,
          deadline: 'Requested ${order.createdAt}',
          cargoSummary: '${order.buyerName} • ${order.agreedPaymentBasis.label}',
          needsCooling: !isShort ||
              order.commodity.toLowerCase().contains('vegetable') ||
              order.commodity.toLowerCase().contains('tomato'),
          shipperName: order.buyerName,
          escrowNote: 'Payment held in Verdi Escrow',
          sourceOrder: order,
        ),
      );
    }

    if (isDemo) {
      const demoLoads = [
        _LoadBoardItem(
          id: 'DEMO-LOAD-101',
          cropName: 'Fresh Tomatoes',
          cropCategory: 'Tomatoes',
          corridorTag: 'Chiredzi - Harare',
          title: '12.5T Fresh Tomatoes',
          origin: 'Chiredzi East Co-op',
          destination: 'Mbare Market, Harare',
          distanceKm: 420,
          totalPayout: 380.00,
          deadline: 'Pickup by 14:00 Today',
          cargoSummary: '625 ventilated crates • Keep at 12°C–15°C',
          needsCooling: true,
          shipperName: 'Chiredzi East Farmers Co-op',
          escrowNote: '\$380.00 protected in escrow',
        ),
        _LoadBoardItem(
          id: 'DEMO-LOAD-102',
          cropName: 'White Maize Grain',
          cropCategory: 'Maize',
          corridorTag: 'Mvurwi - Bulawayo',
          title: '28.0T White Maize Grain',
          origin: 'Mvurwi Grain Silo',
          destination: 'Bulawayo Milling Plant',
          distanceKm: 540,
          totalPayout: 720.00,
          deadline: 'Pickup Tomorrow 08:00',
          cargoSummary: '560 sealed 50kg bags • Dry bulk ventilation',
          needsCooling: false,
          shipperName: 'Mvurwi Grain Producers Assoc.',
          escrowNote: '\$720.00 protected in escrow',
        ),
        _LoadBoardItem(
          id: 'DEMO-LOAD-103',
          cropName: 'Soybeans Grade 1',
          cropCategory: 'Soybeans',
          corridorTag: 'Marondera - Harare',
          title: '18.0T Graded Soybeans',
          origin: 'Marondera Outgrowers Depot',
          destination: 'Chitungwiza Oilseed Mill',
          distanceKm: 92,
          totalPayout: 245.00,
          deadline: 'Pickup Today 16:00',
          cargoSummary: '360 woven bags • Standard covered deck',
          needsCooling: false,
          shipperName: 'Mashonaland Oilseed Co-op',
          escrowNote: '\$245.00 protected in escrow',
        ),
      ];

      for (final d in demoLoads) {
        if (!_acceptedBoardIds.contains(d.id)) {
          items.add(d);
        }
      }
    }

    return items.where((item) {
      final matchesCrop =
          _selectedCrop == 'All Crops' || item.cropCategory == _selectedCrop;
      final matchesCorridor = _selectedCorridor == 'All Corridors' ||
          item.corridorTag == _selectedCorridor;
      return matchesCrop && matchesCorridor;
    }).toList();
  }

  String _inferCropCategory(String commodity) {
    final lower = commodity.toLowerCase();
    if (lower.contains('tomato')) return 'Tomatoes';
    if (lower.contains('maize')) return 'Maize';
    if (lower.contains('wheat')) return 'Wheat';
    if (lower.contains('soy')) return 'Soybeans';
    if (lower.contains('vegetable') || lower.contains('rape') || lower.contains('covo')) {
      return 'Vegetables';
    }
    return 'All Crops';
  }

  void _acceptLoad(_LoadBoardItem item) {
    if (item.sourceOrder != null) {
      ref
          .read(agriLogisticsProvider.notifier)
          .acceptTransportOrder(item.sourceOrder!);
    } else {
      final synthetic = TransportOrder(
        id: item.id,
        buyerId: 'SHIP-${item.id}',
        buyerName: item.shipperName,
        tier: item.distanceKm > 80
            ? LogisticsTier.longDistance
            : LogisticsTier.shortTrip,
        originAddress: item.origin,
        originLatitude: -17.8,
        originLongitude: 31.0,
        destinationAddress: item.destination,
        destinationLatitude: -20.1,
        destinationLongitude: 28.6,
        agreedPaymentBasis: PaymentBasis.perKm,
        quotedPrice: item.totalPayout,
        commodity: item.cropName,
        totalWeightKg: item.title.contains('28.0T') ? 28000 : 12500,
        createdAt: 'Just now',
      );
      ref.read(agriLogisticsProvider.notifier).acceptTransportOrder(synthetic);
      setState(() => _acceptedBoardIds.add(item.id));
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF16A34A),
        content: Text(
          'Load accepted: ${item.title}. e-Waybill added to My Trips & Fleet.',
        ),
        action: SnackBarAction(
          label: 'View Trips',
          textColor: Colors.white,
          onPressed: () =>
              ref.read(transporterHubTabProvider.notifier).state = 1,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logisticsState = ref.watch(agriLogisticsProvider);
    final isDemo = ref.watch(isDemoModeProvider);
    final loads = _buildAvailableLoads(logisticsState, isDemo);
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 640;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: double.infinity),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 14 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filter Card: Simple Crop & Corridor Chips
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.filter_alt_outlined,
                          size: 18,
                          color: Color(0xFF16A34A),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Filter by Crop Type',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _cropFilters.map((crop) {
                        final selected = _selectedCrop == crop;
                        return ChoiceChip(
                          label: Text(
                            crop,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFF475569),
                            ),
                          ),
                          selected: selected,
                          selectedColor:
                              const Color(0xFF16A34A).withValues(alpha: 0.12),
                          backgroundColor: const Color(0xFFF8FAFC),
                          side: BorderSide(
                            color: selected
                                ? const Color(0xFF16A34A)
                                : const Color(0xFFE2E8F0),
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedCrop = crop),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(
                          Icons.alt_route_rounded,
                          size: 18,
                          color: Color(0xFF2563EB),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Filter by Corridor',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _corridorFilters.map((corridor) {
                        final selected = _selectedCorridor == corridor;
                        return ChoiceChip(
                          label: Text(
                            corridor,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? const Color(0xFF2563EB)
                                  : const Color(0xFF475569),
                            ),
                          ),
                          selected: selected,
                          selectedColor:
                              const Color(0xFF2563EB).withValues(alpha: 0.12),
                          backgroundColor: const Color(0xFFF8FAFC),
                          side: BorderSide(
                            color: selected
                                ? const Color(0xFF2563EB)
                                : const Color(0xFFE2E8F0),
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedCorridor = corridor),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Row(
                children: [
                  Text(
                    'Available Crop Loads (${loads.length})',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const Spacer(),
                  if (_selectedCrop != 'All Crops' ||
                      _selectedCorridor != 'All Corridors')
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _selectedCrop = 'All Crops';
                          _selectedCorridor = 'All Corridors';
                        });
                      },
                      icon: const Icon(Icons.clear, size: 15),
                      label: const Text('Reset Filters'),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              if (loads.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.local_shipping_outlined,
                        size: 42,
                        color: Color(0xFF94A3B8),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No crop loads match this filter right now',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isDemo
                            ? 'Reset your crop or corridor filter to see active farm pickup bids.'
                            : 'Turn on Offline Demo Mode in your profile menu to preview sample crop loads, or wait for live farm dispatch requests.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: loads.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) =>
                      _buildLoadCard(loads[idx], isMobile),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadCard(_LoadBoardItem item, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.corridorTag,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF16A34A),
                      ),
                    ),
                  ),
                  if (item.needsCooling)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0284C7).withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.ac_unit_rounded,
                            size: 12,
                            color: Color(0xFF0284C7),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Cold-Chain Preferred',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0284C7),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              // Clear Payout Badges ($ Total and $/km)
              Wrap(
                spacing: 8,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      '\$${item.totalPayout.toStringAsFixed(0)} Total',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF15803D),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      '\$${item.ratePerKm.toStringAsFixed(2)}/km',
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0369A1),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            item.title,
            style: GoogleFonts.inter(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),

          Row(
            children: [
              const Icon(
                Icons.my_location_rounded,
                size: 15,
                color: Color(0xFF16A34A),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '${item.origin}  ->  ${item.destination} (${item.distanceKm.toStringAsFixed(0)} km)',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Text(
            '${item.cargoSummary} • ${item.deadline}',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 14),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 15,
                    color: Color(0xFF16A34A),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    item.escrowNote,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF16A34A),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Counter-bid submitted for ${item.title}. Shipper notified.',
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF334155),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Submit Bid'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _acceptLoad(item),
                    icon: const Icon(Icons.check_circle_outline, size: 17),
                    label: const Text('Accept Load'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TAB 2: MY TRIPS & FLEET (Waybills + e-POD/Temp Log, Pre-Trip Check, Fleet, Wallet)
// ─────────────────────────────────────────────────────────────────────────────

class _MyTripsAndFleetTab extends ConsumerStatefulWidget {
  const _MyTripsAndFleetTab();

  @override
  ConsumerState<_MyTripsAndFleetTab> createState() =>
      _MyTripsAndFleetTabState();
}

class _MyTripsAndFleetTabState extends ConsumerState<_MyTripsAndFleetTab> {
  bool _tiresChecked = true;
  bool _brakesChecked = true;
  bool _coolingChecked = true;
  bool _fuelChecked = false;
  bool _safetyKitChecked = true;

  void _showTemperatureLogProof(MasterWaybill wb) {
    final targetTemp = wb.requiredTempMax != null
        ? '+${wb.requiredTempMin?.toStringAsFixed(1)}°C to +${wb.requiredTempMax?.toStringAsFixed(1)}°C'
        : 'Ambient Dry Sealed (+15°C to +22°C)';
    final currentTemp = wb.currentTemp != null
        ? '+${wb.currentTemp!.toStringAsFixed(1)}°C'
        : '+3.4°C';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.thermostat_rounded, color: Color(0xFF0284C7)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Temperature Log Proof',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF16A34A).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: Color(0xFF16A34A),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Waybill ${wb.waybillNumber} • COMPLIANT',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: const Color(0xFF15803D),
                            ),
                          ),
                          Text(
                            'Current: $currentTemp • Target: $targetTemp',
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              color: const Color(0xFF334155),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Recent Cold-Chain Sensor Checkpoints',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              _tempReadingRow('Loading Bay Seal Closed', '+3.2°C', '08:15 CAT'),
              _tempReadingRow('Mid-Corridor Weighbridge', '+3.5°C', '11:30 CAT'),
              _tempReadingRow('Latest In-Cab Sync', currentTemp, 'Just now'),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _tempReadingRow(String label, String reading, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 15, color: Color(0xFF16A34A)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF334155),
              ),
            ),
          ),
          Text(
            reading,
            style: GoogleFonts.inter(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0284C7),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            time,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signOneTapEpod(MasterWaybill wb) async {
    await ref
        .read(agriLogisticsProvider.notifier)
        .submitDischargeInspectionAndSettle(
          waybill: wb,
          receivedWeightKg: wb.totalQuantityKg,
          receivedGrade: 'Grade A Fresh',
          receivedMoisturePercentage: 12.4,
          spoilageLossKg: 0.0,
          inspectorName: 'Receiver Signed (1-Tap e-POD)',
          signatureData: 'EPOD-${wb.waybillNumber}',
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF16A34A),
        content: Text(
          'e-POD signed for ${wb.waybillNumber}. \$${wb.totalFreightFee.toStringAsFixed(2)} released to your wallet!',
        ),
      ),
    );
  }

  void _showRegisterVehicleDialog() {
    final driverCtrl = TextEditingController(
      text: ref.read(agriLogisticsProvider).carrierProfile.carrierName,
    );
    final plateCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final capacityCtrl = TextEditingController(text: '15 Tonnes');
    bool coldChain = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              const Icon(Icons.local_shipping_rounded, color: Color(0xFF16A34A)),
              const SizedBox(width: 8),
              Text(
                'Register New Vehicle',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: modelCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Truck Model (e.g. Isuzu FTR Reefer)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: plateCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Registration Plate (e.g. AEK-4421)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: capacityCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Payload Capacity (e.g. 15 Tonnes)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: driverCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Primary Driver',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: const Text('Cold-Chain Refrigeration Equipped'),
                    value: coldChain,
                    activeColor: const Color(0xFF16A34A),
                    contentPadding: EdgeInsets.zero,
                    onChanged: (v) => setModalState(() => coldChain = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (plateCtrl.text.trim().isEmpty ||
                    modelCtrl.text.trim().isEmpty) {
                  return;
                }
                final now = DateTime.now().millisecondsSinceEpoch;
                final newTruck = TruckItem(
                  id: 'truck-$now',
                  driver: driverCtrl.text.trim().isEmpty
                      ? 'Lead Carrier'
                      : driverCtrl.text.trim(),
                  vehicle:
                      '${coldChain ? "Reefer Cold-Chain" : "Dry Cargo Truck"} (${capacityCtrl.text.trim()})',
                  plateNumber: plateCtrl.text.trim().toUpperCase(),
                  regNumber: 'SADC-${now % 10000}',
                  color: 'White',
                  model: modelCtrl.text.trim(),
                  from: 'Harare / Chiredzi Corridor',
                  eta: 'Available Now',
                  costPerKm: coldChain ? 0.35 : 0.25,
                  rating: 5.0,
                  status: 'Ready for dispatch',
                );
                ref.read(trucksListProvider.notifier).addTruck(newTruck);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: const Color(0xFF16A34A),
                    content: Text(
                      'Registered ${newTruck.model} (${newTruck.plateNumber})',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
              ),
              child: const Text('Save Vehicle'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logisticsState = ref.watch(agriLogisticsProvider);
    final profile = logisticsState.carrierProfile;
    final waybills = logisticsState.activeWaybills;
    final activeWaybills = waybills
        .where((w) => w.status != ShipmentStatus.delivered)
        .toList();
    final pastWaybills = waybills
        .where((w) => w.status == ShipmentStatus.delivered)
        .toList();
    final trucks = ref.watch(trucksListProvider);
    final payments = ref.watch(paymentsListProvider);
    final isDemo = ref.watch(isDemoModeProvider);
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 720;

    final completedChecks = (_tiresChecked ? 1 : 0) +
        (_brakesChecked ? 1 : 0) +
        (_coolingChecked ? 1 : 0) +
        (_fuelChecked ? 1 : 0) +
        (_safetyKitChecked ? 1 : 0);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: double.infinity),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 14 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Active & Past Waybills
              _sectionHeader(
                'Active & Past Waybills',
                '1-tap digital delivery confirmation (e-POD) and cold-chain log proofs',
                Icons.receipt_long_outlined,
                const Color(0xFF16A34A),
              ),
              const SizedBox(height: 10),
              if (waybills.isEmpty)
                _emptyBox('No active or completed waybills yet.')
              else ...[
                ...activeWaybills.map((wb) => _buildWaybillTile(wb, isActive: true)),
                ...pastWaybills.map((wb) => _buildWaybillTile(wb, isActive: false)),
              ],
              const SizedBox(height: 22),

              // 2. Two-column Pre-Trip Checklist + Registered Vehicles on Desktop
              if (isMobile) ...[
                _buildChecklistCard(completedChecks),
                const SizedBox(height: 18),
                _buildFleetCard(profile, trucks),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildChecklistCard(completedChecks)),
                    const SizedBox(width: 18),
                    Expanded(child: _buildFleetCard(profile, trucks)),
                  ],
                ),

              const SizedBox(height: 22),

              // 3. Earnings, Fuel & Toll Settlements
              _sectionHeader(
                'Earnings, Fuel & Toll Settlements',
                'Driver wallet balance, haulage payouts & trip expenses',
                Icons.account_balance_wallet_outlined,
                const Color(0xFF2563EB),
              ),
              const SizedBox(height: 10),
              _buildSettlementsCard(profile, payments, isDemo),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _emptyBox(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        message,
        style: GoogleFonts.inter(color: const Color(0xFF64748B)),
      ),
    );
  }

  Widget _buildWaybillTile(MasterWaybill wb, {required bool isActive}) {
    final stageIndex = wb.status == ShipmentStatus.pendingPickup
        ? 0
        : (wb.status == ShipmentStatus.delivered ? 2 : 1);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive
              ? const Color(0xFF16A34A).withValues(alpha: 0.35)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      wb.waybillNumber,
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1D4ED8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: wb.status.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      wb.status.label,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: wb.status.color,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                '\$${wb.totalFreightFee.toStringAsFixed(2)}',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF16A34A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${wb.origin}  ->  ${wb.destination}',
            style: GoogleFonts.inter(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Vehicle: ${wb.vehiclePlate} • ETA: ${wb.estimatedDeliveryTime}',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 12),

          // Progress Steps: Loading -> In Transit -> Delivered
          Row(
            children: [
              _tripStageChip('Loading', stageIndex >= 0),
              Expanded(
                child: Container(
                  height: 2,
                  color: stageIndex >= 1
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              _tripStageChip('In Transit', stageIndex >= 1),
              Expanded(
                child: Container(
                  height: 2,
                  color: stageIndex >= 2
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              _tripStageChip('Delivered', stageIndex >= 2),
            ],
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _showTemperatureLogProof(wb),
                icon: const Icon(Icons.thermostat_outlined, size: 16),
                label: Text(
                  wb.currentTemp != null
                      ? 'Temp Log (+${wb.currentTemp!.toStringAsFixed(1)}°C)'
                      : 'Temperature Log Proof',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0284C7),
                  side: BorderSide(
                    color: const Color(0xFF0284C7).withValues(alpha: 0.45),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              if (wb.status != ShipmentStatus.delivered)
                ElevatedButton.icon(
                  onPressed: () => _signOneTapEpod(wb),
                  icon: const Icon(Icons.verified_outlined, size: 16),
                  label: const Text('1-Tap Sign e-POD'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: 15,
                        color: Color(0xFF15803D),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'e-POD Signed & Settled',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tripStageChip(String label, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: active ? const Color(0xFF15803D) : const Color(0xFF64748B),
        ),
      ),
    );
  }

  Widget _buildChecklistCard(int completedCount) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.fact_check_outlined,
                color: Color(0xFF16A34A),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Driver Pre-Trip Safety Checklist',
                  style: GoogleFonts.inter(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$completedCount / 5 Done',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF16A34A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _checkTile(
            'Tire pressure & axle tread inspection',
            _tiresChecked,
            (v) => setState(() => _tiresChecked = v ?? false),
          ),
          _checkTile(
            'Brake pressure & fluid levels checked',
            _brakesChecked,
            (v) => setState(() => _brakesChecked = v ?? false),
          ),
          _checkTile(
            'Reefer cooling pre-chilled (+2°C to +4°C)',
            _coolingChecked,
            (v) => setState(() => _coolingChecked = v ?? false),
          ),
          _checkTile(
            'Fuel tank topped (> 500 km range)',
            _fuelChecked,
            (v) => setState(() => _fuelChecked = v ?? false),
          ),
          _checkTile(
            'Emergency kit & roadside triangles onboard',
            _safetyKitChecked,
            (v) => setState(() => _safetyKitChecked = v ?? false),
          ),
        ],
      ),
    );
  }

  Widget _checkTile(
    String label,
    bool value,
    ValueChanged<bool?> onChanged,
  ) {
    return CheckboxListTile(
      value: value,
      onChanged: onChanged,
      dense: true,
      contentPadding: EdgeInsets.zero,
      activeColor: const Color(0xFF16A34A),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF334155),
        ),
      ),
    );
  }

  Widget _buildFleetCard(CarrierProfile profile, List<TruckItem> trucks) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_shipping_outlined,
                color: Color(0xFFF97316),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Registered Vehicles (${trucks.isEmpty ? 1 : trucks.length})',
                  style: GoogleFonts.inter(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _showRegisterVehicleDialog,
                icon: const Icon(Icons.add, size: 15),
                label: const Text('Register Vehicle'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  textStyle: GoogleFonts.inter(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (trucks.isEmpty)
            _vehicleRow(
              profile.vehicle.model,
              profile.vehicle.registrationNumber,
              profile.vehicle.hasColdChain ? 'Cold-Chain' : 'Dry Cargo',
              'Active Primary',
            )
          else
            ...trucks.take(4).map(
                  (t) => _vehicleRow(
                    t.model,
                    t.plateNumber,
                    t.vehicle,
                    t.status,
                  ),
                ),
        ],
      ),
    );
  }

  Widget _vehicleRow(
    String model,
    String plate,
    String capability,
    String status,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF97316).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.fire_truck_outlined,
              size: 18,
              color: Color(0xFFF97316),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$model ($plate)',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  capability,
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: GoogleFonts.inter(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF15803D),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettlementsCard(
    CarrierProfile profile,
    List<PaymentItem> payments,
    bool isDemo,
  ) {
    final settlementRows = [
      (
        'Haul Settlement • WB-AG-2026-9081',
        'Chiredzi -> Mbare Produce Hub',
        '+\$480.00',
        true,
        'Escrow Released'
      ),
      (
        'Diesel Fuel Card • Zuva Station',
        'Harare South Depot (140 Litres)',
        '-\$218.00',
        false,
        'Auto-Deducted'
      ),
      (
        'ZINARA Highway Toll Pass',
        'Beitbridge - Masvingo Corridor',
        '-\$32.00',
        false,
        'Cleared'
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DRIVER WALLET BALANCE',
                    style: GoogleFonts.inter(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF64748B),
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'US\$ ${profile.walletBalance.toStringAsFixed(2)}',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF16A34A),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () =>
                    ref.read(appStateProvider.notifier).setNavIndex(16),
                icon: const Icon(Icons.payments_outlined, size: 16),
                label: const Text('Open Full Settlement Ledger'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFFE2E8F0)),
          const SizedBox(height: 10),
          if (!isDemo && payments.isEmpty)
            Text(
              'No fuel or trip settlements recorded yet.',
              style: GoogleFonts.inter(
                fontSize: 12.5,
                color: const Color(0xFF64748B),
              ),
            )
          else
            ...settlementRows.map(
              (row) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: row.$4
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFF1F5F9),
                      child: Icon(
                        row.$4
                            ? Icons.arrow_downward_rounded
                            : Icons.local_gas_station_outlined,
                        size: 16,
                        color: row.$4
                            ? const Color(0xFF16A34A)
                            : const Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.$1,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            '${row.$2} • ${row.$5}',
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      row.$3,
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: row.$4
                            ? const Color(0xFF16A34A)
                            : const Color(0xFF0F172A),
                      ),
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

/// Shared modal triggered from Transporter Top-Right Profile Menu ("Truck KYC & Permits")
void showTransporterKycDialog(BuildContext context, CarrierProfile profile) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          const Icon(Icons.verified_user_rounded, color: Color(0xFF16A34A)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Truck KYC & Corridor Permits',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _kycItem('Carrier Entity', profile.carrierName, true),
            _kycItem(
              'Primary Plate & Vehicle',
              '${profile.vehicle.registrationNumber} • ${profile.vehicle.model}',
              true,
            ),
            _kycItem('Export / EUDR Transit Permit', profile.eudrPermitCode, true),
            _kycItem('Cold-Chain Calibration Cert', 'Valid through Dec 2026', true),
            _kycItem('Commercial Goods Insurance', 'Active Coverage Verified', true),
          ],
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
          ),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

Widget _kycItem(String title, String value, bool verified) {
  return Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFE2E8F0)),
    ),
    child: Row(
      children: [
        Icon(
          verified ? Icons.check_circle : Icons.pending_outlined,
          size: 17,
          color: const Color(0xFF16A34A),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: const Color(0xFF64748B),
                ),
              ),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

