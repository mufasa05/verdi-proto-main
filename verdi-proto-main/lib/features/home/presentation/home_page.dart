import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/mock_app_data.dart';
import '../../../state/app_state.dart';
import '../../../state/platform_data_state.dart';
import '../../auth/state/auth_state.dart';
import '../../admin/presentation/admin_dashboard_page.dart';
import '../../admin/presentation/user_identity_control_page.dart';
import '../../admin/presentation/admin_user_activity_page.dart';
import '../../admin/presentation/admin_system_health_page.dart';
import '../../logistics/data/agri_logistics_models.dart';
import '../../logistics/presentation/transporter_telemetry_page.dart';
import '../../logistics/state/agri_logistics_state.dart';
import '../../agri_expert/data/agri_expert_models.dart';
import '../../agri_expert/state/agri_expert_state.dart';
import 'widgets/home_header.dart';
import 'widgets/home_insight_strip.dart';
import '../../government/presentation/government_page.dart';

/// Clean Command Center Home Page.
/// Reduces clutter by 60% with a strict 3-Section layout:
/// Section 1: Priority Queue (Urgent 24h Action items)
/// Section 2: Quick Actions Grid (2x2 Grid customized by UserRole)
/// Section 3: Collapsible Accordions (Market Pulse, Activity, Logistics)
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  static const green = Color(0xFF16A34A);
  static const dark = Color(0xFF0F172A);
  static const cream = Color(0xFFF8FAFC);
  static const muted = Color(0xFF64748B);

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _isMarketPulseExpanded = false;
  bool _isRecentActivityExpanded = false;
  bool _isLogisticsExpanded = true;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(appStateProvider.select((s) => s.role));
    final userName = ref.watch(authStateProvider.select((a) => a.user?.fullName ?? MockAppData.farmerName));
    final roleLabel = role.label;

    return Scaffold(
      backgroundColor: HomePage.cream,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: double.infinity),
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: MediaQuery.of(context).size.width < 600
                  ? const EdgeInsets.all(14)
                  : const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ───────────────────────────────────────────────────────────
                  // TOP HEADER
                  // ───────────────────────────────────────────────────────────
                  HomeHeader(
                    greeting: _greeting(),
                    farmerName: userName,
                    location: MockAppData.location,
                    roleLabel: roleLabel,
                  ),
                  const SizedBox(height: 14),

                  // ───────────────────────────────────────────────────────────
                  // INTELLIGENCE CENTER (For All Roles)
                  // ───────────────────────────────────────────────────────────
                  _buildSectionTitle(
                    'INTELLIGENCE CENTER',
                    'AI-driven suggestions & platform observations',
                    Icons.psychology_outlined,
                    const Color(0xFF7C3AED),
                  ),
                  const SizedBox(height: 8),
                  HomeInsightStrip(role: role),
                  const SizedBox(height: 14),

                  // ───────────────────────────────────────────────────────────
                  // SECTION 1: PRIORITY QUEUE (Full Width - Max 4 Cards)
                  // ───────────────────────────────────────────────────────────
                  _buildSectionTitle(
                    'PRIORITY QUEUE',
                    'Requires action in the next 24 hours',
                    Icons.warning_amber_rounded,
                    const Color(0xFFDC2626),
                  ),
                  const SizedBox(height: 8),
                  _PriorityQueueSection(role: role),
                  const SizedBox(height: 14),

                  // ───────────────────────────────────────────────────────────
                  // STREAMLINED PRIMARY BOTTOM SECTIONS (Farmer, Transporter, Consumer)
                  // ───────────────────────────────────────────────────────────
                  if (role == UserRole.farmer) ...[
                    _buildFarmOperationsCta(ref),
                    const SizedBox(height: 8),
                  ],

                  if (role == UserRole.transporter) ...[
                    _buildTransporterHomeBottomSection(ref),
                    const SizedBox(height: 8),
                  ],

                  if (role == UserRole.consumer) ...[
                    _buildConsumerMarketplaceCta(ref),
                    const SizedBox(height: 8),
                  ],

                  if (role == UserRole.buyer) ...[
                    _buildBuyerTradeSourcingCta(ref),
                    const SizedBox(height: 8),
                  ],

                  if (role == UserRole.expert) ...[
                    _buildExpertExtensionCta(ref),
                    const SizedBox(height: 8),
                  ],

                  // ───────────────────────────────────────────────────────────
                  // OTHER ROLES (Quick Actions & Platform Summary Drawers)
                  // ───────────────────────────────────────────────────────────
                  if (role != UserRole.farmer &&
                      role != UserRole.transporter &&
                      role != UserRole.consumer &&
                      role != UserRole.buyer &&
                      role != UserRole.expert) ...[
                    // SECTION 2: QUICK ACTIONS (2x2 Grid - Role Specific)
                    _buildSectionTitle(
                      'QUICK ACTIONS',
                      'Operational shortcuts for $roleLabel role',
                      Icons.bolt,
                      HomePage.green,
                    ),
                    const SizedBox(height: 12),
                    _RoleQuickActionsGrid(role: role),
                    const SizedBox(height: 24),

                    // SECTION 3: COLLAPSIBLE ACCORDIONS
                    _buildSectionTitle(
                      'PLATFORM SUMMARY & MODULE DRAWERS',
                      'Expand for live market, activity timeline, and logistics',
                      Icons.grid_view_rounded,
                      HomePage.dark,
                    ),
                    const SizedBox(height: 12),

                    // Accordion 1: Market Pulse
                    _AccordionTile(
                      title: 'Market Pulse',
                      subtitle: ref.watch(isDemoModeProvider)
                          ? 'Tomatoes \$1.54/kg ↑12% • White Maize \$280/Ton'
                          : 'Live market price telemetry baseline',
                      icon: Icons.trending_up_rounded,
                      iconColor: const Color(0xFF16A34A),
                      isExpanded: _isMarketPulseExpanded,
                      onToggle: () => setState(() => _isMarketPulseExpanded = !_isMarketPulseExpanded),
                      actionButtonLabel: 'View Trade Hub',
                      onAction: () => ref.read(appStateProvider.notifier).setNavIndex(19),
                      child: _buildMarketPulseContent(ref),
                    ),
                    const SizedBox(height: 10),

                    // Accordion 2: Recent Activity (Admin Only)
                    if (role == UserRole.admin) ...[
                      _AccordionTile(
                        title: 'Recent Platform Activity',
                        subtitle: ref.watch(isDemoModeProvider)
                            ? '3 chronological system items recorded recently'
                            : 'System audit log timeline',
                        icon: Icons.history_rounded,
                        iconColor: const Color(0xFF2563EB),
                        isExpanded: _isRecentActivityExpanded,
                        onToggle: () => setState(() => _isRecentActivityExpanded = !_isRecentActivityExpanded),
                        actionButtonLabel: 'View All Logs',
                        onAction: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AdminUserActivityPage()),
                          );
                        },
                        child: _buildRecentActivityContent(ref),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Accordion 3: Nearby Logistics
                    _AccordionTile(
                      title: 'Nearby Logistics Hub',
                      subtitle: ref.watch(isDemoModeProvider)
                          ? '4 fleet transport trucks available in Chiredzi'
                          : '0 active transport trucks in range',
                      icon: Icons.local_shipping_outlined,
                      iconColor: const Color(0xFFF97316),
                      isExpanded: _isLogisticsExpanded,
                      onToggle: () => setState(() => _isLogisticsExpanded = !_isLogisticsExpanded),
                      actionButtonLabel: 'Open Logistics Hub',
                      onAction: () => ref.read(appStateProvider.notifier).setNavIndex(5),
                      child: _buildLogisticsContent(ref),
                    ),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: HomePage.dark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '•  $subtitle',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: HomePage.muted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildFarmOperationsCta(WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF16A34A), Color(0xFF0F766E)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF16A34A).withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => ref.read(appStateProvider.notifier).setNavIndex(11),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.agriculture_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Open Farm Operations Hub',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'Manage crops, irrigation, livestock, inputs & field logbooks',
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF16A34A),
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransporterHomeBottomSection(WidgetRef ref) {
    final logistics = ref.watch(agriLogisticsProvider);
    final isDemo = ref.watch(isDemoModeProvider);
    final activeWaybill = logistics.activeWaybills.isNotEmpty
        ? logistics.activeWaybills.first
        : null;
    final stageIndex = activeWaybill == null
        ? 0
        : (activeWaybill.status == ShipmentStatus.pendingPickup
            ? 0
            : (activeWaybill.status == ShipmentStatus.delivered ? 2 : 1));
    final width = MediaQuery.of(context).size.width;
    final isNarrow = width < 680;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          'ACTIVE TRIP & NAVIGATION',
          'Current haul progress and quick dispatch links',
          Icons.local_shipping_outlined,
          const Color(0xFF16A34A),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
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
          child: (!isDemo && activeWaybill == null)
              ? Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.route_outlined,
                        color: Color(0xFF16A34A),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No Active Trip Assigned',
                            style: GoogleFonts.inter(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: HomePage.dark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Browse available crop loads to start a haul and track delivery progress here.',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: HomePage.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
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
                                color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                activeWaybill?.waybillNumber ?? 'WB-AG-2026-9081',
                                style: GoogleFonts.inter(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF16A34A),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Cooling: +${(activeWaybill?.currentTemp ?? logistics.liveReeferTemp).toStringAsFixed(1)}°C OK',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0284C7),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'ETA: ${activeWaybill?.estimatedDeliveryTime ?? "Today at 16:45 CAT"}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: HomePage.dark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${activeWaybill?.origin ?? "Chiredzi East Co-op"}  ->  ${activeWaybill?.destination ?? "Mbare Market, Harare"}',
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: HomePage.dark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _tripProgressNode('Loading', stageIndex >= 0),
                        Expanded(
                          child: Container(
                            height: 3,
                            color: stageIndex >= 1
                                ? const Color(0xFF16A34A)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        _tripProgressNode('In Transit', stageIndex >= 1),
                        Expanded(
                          child: Container(
                            height: 3,
                            color: stageIndex >= 2
                                ? const Color(0xFF16A34A)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        _tripProgressNode('Delivered', stageIndex >= 2),
                      ],
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        if (isNarrow)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _transporterPrimaryCta(
                label: 'Browse Available Loads',
                icon: Icons.local_shipping_rounded,
                isPrimary: true,
                onTap: () {
                  ref.read(transporterHubTabProvider.notifier).state = 0;
                  ref.read(appStateProvider.notifier).setNavIndex(5);
                },
              ),
              const SizedBox(height: 10),
              _transporterPrimaryCta(
                label: 'Open Trip & Fleet Manager',
                icon: Icons.route_rounded,
                isPrimary: false,
                onTap: () {
                  ref.read(transporterHubTabProvider.notifier).state = 1;
                  ref.read(appStateProvider.notifier).setNavIndex(5);
                },
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: _transporterPrimaryCta(
                  label: 'Browse Available Loads',
                  icon: Icons.local_shipping_rounded,
                  isPrimary: true,
                  onTap: () {
                    ref.read(transporterHubTabProvider.notifier).state = 0;
                    ref.read(appStateProvider.notifier).setNavIndex(5);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _transporterPrimaryCta(
                  label: 'Open Trip & Fleet Manager',
                  icon: Icons.route_rounded,
                  isPrimary: false,
                  onTap: () {
                    ref.read(transporterHubTabProvider.notifier).state = 1;
                    ref.read(appStateProvider.notifier).setNavIndex(5);
                  },
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _tripProgressNode(String label, bool done) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: done ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: done ? const Color(0xFF15803D) : const Color(0xFF64748B),
        ),
      ),
    );
  }

  Widget _transporterPrimaryCta({
    required String label,
    required IconData icon,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: isPrimary
            ? const LinearGradient(
                colors: [Color(0xFF16A34A), Color(0xFF0F766E)],
              )
            : null,
        color: isPrimary ? null : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: isPrimary ? null : Border.all(color: const Color(0xFF16A34A)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isPrimary ? Colors.white : const Color(0xFF16A34A),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: isPrimary ? Colors.white : const Color(0xFF16A34A),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConsumerMarketplaceCta(WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF16A34A), Color(0xFF0F766E)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF16A34A).withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => ref.read(appStateProvider.notifier).setNavIndex(1),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Browse Fresh Marketplace',
                        style: GoogleFonts.inter(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Shop farm-fresh vegetables, grains & eggs with verified farm origins',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF16A34A),
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBuyerTradeSourcingCta(WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF16A34A), Color(0xFF0F766E)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF16A34A).withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            ref.read(buyerTradeSourcingTabProvider.notifier).state = 0;
            ref.read(appStateProvider.notifier).setNavIndex(19);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.business_center_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Open Trade & Sourcing Hub',
                        style: GoogleFonts.inter(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Source EUDR-verified bulk lots, negotiate contracts & manage trade intelligence',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF16A34A),
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpertExtensionCta(WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF16A34A), Color(0xFF0F766E)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF16A34A).withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            ref.read(expertExtensionTabProvider.notifier).state = 0;
            ref.read(appStateProvider.notifier).setNavIndex(29);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.agriculture_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Open Agritex Extension Hub',
                        style: GoogleFonts.inter(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Manage Ward Operations, Offline Surveys, GIS Rx & Emergency Broadcasts',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF16A34A),
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMarketPulseContent(WidgetRef ref) {
    return Column(
      children: [
        const SizedBox(height: 8),
        _buildMarketPulseRow('Tomatoes (Auction)', '\$1.54 / kg', '+12.4%', true),
        _buildMarketPulseRow('White Maize (Bulk)', '\$280.00 / Ton', '+4.2%', true),
        _buildMarketPulseRow('Soybeans (Grade A)', '\$410.00 / Ton', '-1.5%', false),
        _buildMarketPulseRow('Hass Avocados (Export)', '\$3.20 / kg', '+8.0%', true),
        _buildMarketPulseRow('Sugar Beans (Certified)', '\$1.20 / kg', '+5.5%', true),
      ],
    );
  }

  Widget _buildMarketPulseRow(String name, String price, String change, bool isUp) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: HomePage.dark)),
          Row(
            children: [
              Text(price, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: HomePage.dark)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isUp ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  change,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isUp ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivityContent(WidgetRef ref) {
    final liveEvents = ref.watch(platformActivityProvider);
    final displayEvents = liveEvents.take(4).toList();

    if (displayEvents.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.history_toggle_off, size: 16, color: HomePage.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'No live platform activities recorded yet. User actions will stream here in real time.',
                style: GoogleFonts.inter(fontSize: 12, color: HomePage.muted, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        const SizedBox(height: 8),
        ...displayEvents.map((evt) {
          final color = switch (evt.userRole) {
            UserRole.farmer => const Color(0xFF16A34A),
            UserRole.transporter => const Color(0xFFF97316),
            UserRole.buyer => const Color(0xFF2563EB),
            UserRole.admin => const Color(0xFF7C3AED),
            _ => const Color(0xFF2563EB),
          };
          final icon = switch (evt.module.toLowerCase()) {
            'marketplace' => Icons.storefront_outlined,
            'logistics' => Icons.local_shipping_outlined,
            'payments' => Icons.payments_outlined,
            'geospatial' => Icons.map_outlined,
            _ => Icons.radar_outlined,
          };
          return _buildActivityItem(
            '${evt.userName}: ${evt.actionTitle}',
            evt.actionDescription,
            evt.timestamp,
            icon,
            color,
          );
        }),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminUserActivityPage()),
              );
            },
            icon: const Icon(Icons.receipt_long_outlined, size: 15),
            label: Text('Open Full Platform Activity (${liveEvents.length} Live Records)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2563EB),
              side: const BorderSide(color: Color(0xFF93C5FD)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem(String title, String desc, String time, IconData icon, Color color) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminUserActivityPage()),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, size: 14, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.bold, color: HomePage.dark)),
                  Text(desc, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(fontSize: 11, color: HomePage.muted)),
                ],
              ),
            ),
            Text(time, style: GoogleFonts.inter(fontSize: 10.5, color: HomePage.muted)),
          ],
        ),
      ),
    );
  }

  Widget _buildLogisticsContent(WidgetRef ref) {
    final trucks = ref.watch(trucksListProvider);
    final available = trucks.where((t) => t.status != 'Offline').take(3).toList();

    if (available.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.local_shipping_outlined, size: 16, color: HomePage.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'No transport trucks currently active in this region. Add a vehicle in the Logistics module to enable live dispatches.',
                style: GoogleFonts.inter(fontSize: 12, color: HomePage.muted, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        const SizedBox(height: 8),
        ...available.map((t) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF97316).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.local_shipping_outlined, color: Color(0xFFF97316), size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${t.driver} • ${t.vehicle}', style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.bold, color: HomePage.dark)),
                        Text('${t.from} • ETA ${t.eta} • Rating ★${t.rating}', style: GoogleFonts.inter(fontSize: 11, color: HomePage.muted)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(t.status, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SECTION 1 WIDGET: PRIORITY QUEUE (Max 4 Cards)
// ─────────────────────────────────────────────────────────────────────────────
class _PriorityQueueSection extends ConsumerWidget {
  final UserRole role;

  const _PriorityQueueSection({required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = _getPriorityCards(context, ref, role);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 750;

        return isDesktop
            ? Row(
                children: cards
                    .map((c) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: c,
                          ),
                        ))
                    .toList(),
              )
            : Column(
                children: cards
                    .map((c) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: c,
                        ))
                    .toList(),
              );
      },
    );
  }

  List<Widget> _getPriorityCards(BuildContext context, WidgetRef ref, UserRole role) {
    final notifier = ref.read(appStateProvider.notifier);
    final isDemo = ref.watch(isDemoModeProvider);
    final orders = ref.watch(ordersListProvider);
    final sessions = ref.watch(liveUserSessionsProvider);
    final onlineCount = sessions.where((s) => s.isOnline).length;
    final double liveGmv = orders.fold(0.0, (sum, o) {
      final val = double.tryParse(o.total.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
      return sum + val;
    });

    if (role == UserRole.admin) {
      if (!isDemo) {
        return [
          _PriorityCard(
            badgeLabel: 'SYSTEM HEALTH',
            badgeColor: const Color(0xFF16A34A),
            title: '8 Microservices Operational',
            subtitle: 'Core API gateway, PostgreSQL & Sentinel spatial services online',
            buttonLabel: 'System Health',
            onTap: () => notifier.setNavIndex(27),
          ),
          _PriorityCard(
            badgeLabel: 'SURVEILLANCE',
            badgeColor: const Color(0xFF7C3AED),
            title: '$onlineCount Live Session${onlineCount > 1 ? "s" : ""} Monitored',
            subtitle: 'Real-time stakeholder audit bus streaming live mutations',
            buttonLabel: 'Inspect Logs',
            onTap: () => notifier.setNavIndex(26),
          ),
          _PriorityCard(
            badgeLabel: 'TRADE ESCROW',
            badgeColor: const Color(0xFF2563EB),
            title: '${orders.length} Live Trade Orders',
            subtitle: orders.isEmpty ? 'Trade pipeline active — ready for buyer orders' : 'US\$ ${liveGmv.toStringAsFixed(0)} logged in smart contract escrow',
            buttonLabel: 'Inspect Trade',
            onTap: () => notifier.setNavIndex(23),
          ),
        ];
      }
      return [
        _PriorityCard(
          badgeLabel: 'CRITICAL AUDIT',
          badgeColor: const Color(0xFFDC2626),
          title: 'Escrow Dispute #ORD-1004',
          subtitle: 'US\$ 144.00 locked — consignee weight variance flagged',
          buttonLabel: 'Review Dispute',
          onTap: () => notifier.setNavIndex(23),
        ),
        _PriorityCard(
          badgeLabel: 'SURVEILLANCE',
          badgeColor: const Color(0xFF7C3AED),
          title: '86 Active Sessions',
          subtitle: 'Multi-role presence across 8 provinces with 24ms mesh latency',
          buttonLabel: 'View Stream',
          onTap: () => notifier.setNavIndex(26),
        ),
        _PriorityCard(
          badgeLabel: 'INFRASTRUCTURE',
          badgeColor: const Color(0xFF16A34A),
          title: 'All Systems 100% OK',
          subtitle: 'SADC cross-border gateways and satellite feeds synchronized',
          buttonLabel: 'Health Telemetry',
          onTap: () => notifier.setNavIndex(27),
        ),
      ];
    }

    if (role == UserRole.expert) {
      final expertState = ref.watch(agriExpertProvider);
      final unsyncedCount = expertState.offlineRecords
          .where((r) => !r.isSyncedToCloud)
          .length;
      final pendingConsults = expertState.consultations
          .where((c) => c.status == ConsultationStatus.scheduled)
          .length;
      return [
        _PriorityCard(
          badgeLabel: 'OFFLINE SYNC',
          badgeColor: const Color(0xFF2563EB),
          title: 'Sync ${unsyncedCount > 0 ? unsyncedCount : 4} Offline Field Surveys',
          subtitle: 'Local ward inspection records cached for Agritex national cloud',
          buttonLabel: 'Sync Surveys',
          onTap: () {
            ref.read(expertExtensionTabProvider.notifier).state = 0;
            notifier.setNavIndex(29);
          },
        ),
        _PriorityCard(
          badgeLabel: 'CONSULTATIONS',
          badgeColor: const Color(0xFF16A34A),
          title: 'Reply to ${pendingConsults > 0 ? pendingConsults : 3} Farmer Consultations',
          subtitle: 'Active Mazowe Ward 4, 5 & Zvimba farmer visits & tele-agronomy',
          buttonLabel: 'Open Consults',
          onTap: () => notifier.setNavIndex(2),
        ),
        _PriorityCard(
          badgeLabel: 'GIS RX PAD',
          badgeColor: const Color(0xFFEA580C),
          title: 'Approve GIS Rx',
          subtitle: 'Fall Armyworm Stage 3 prescription ready for Chinhoyi Ward 2',
          buttonLabel: 'Review GIS Rx',
          onTap: () {
            ref.read(expertExtensionTabProvider.notifier).state = 1;
            notifier.setNavIndex(29);
          },
        ),
      ];
    }

    if (role == UserRole.farmer) {
      return [
        _PriorityCard(
          badgeLabel: 'URGENT',
          badgeColor: const Color(0xFFDC2626),
          title: 'Zone 4 Moisture Low (28%)',
          subtitle: 'Maize crop needs 45 min smart irrigation cycle',
          buttonLabel: 'Start Irrigation',
          onTap: () => notifier.setNavIndex(9),
        ),
        _PriorityCard(
          badgeLabel: 'PRICE ALERT',
          badgeColor: const Color(0xFF16A34A),
          title: 'Tomatoes Up +12.4%',
          subtitle: 'Harare Mbare auction prices at \$1.54/kg peak',
          buttonLabel: 'View Prices',
          onTap: () => notifier.setNavIndex(19),
        ),
        _PriorityCard(
          badgeLabel: 'WEATHER',
          badgeColor: const Color(0xFF2563EB),
          title: '18mm Heavy Rain Expected',
          subtitle: 'Precipitation expected over Chiredzi in 24 hours',
          buttonLabel: 'Weather Radar',
          onTap: () => notifier.setNavIndex(17),
        ),
      ];
    }

    if (role == UserRole.transporter) {
      return [
        _PriorityCard(
          badgeLabel: 'WAYBILL SIGN',
          badgeColor: const Color(0xFF2563EB),
          title: 'Sign e-Waybill WB-AG-2026-9081',
          subtitle: 'Delivery receipt awaits confirmation for Chiredzi -> Harare load',
          buttonLabel: 'Sign e-Waybill',
          onTap: () {
            ref.read(transporterHubTabProvider.notifier).state = 1;
            notifier.setNavIndex(5);
          },
        ),
        _PriorityCard(
          badgeLabel: 'SAFETY CHECK',
          badgeColor: const Color(0xFF16A34A),
          title: 'Complete Pre-Trip Check',
          subtitle: '1 item left (diesel range check) before next haul departure',
          buttonLabel: 'Complete Check',
          onTap: () {
            ref.read(transporterHubTabProvider.notifier).state = 1;
            notifier.setNavIndex(5);
          },
        ),
        _PriorityCard(
          badgeLabel: 'WEATHER ALERT',
          badgeColor: const Color(0xFFEA580C),
          title: 'Route Weather Alert: Beitbridge',
          subtitle: 'Heavy rain expected along southern highway corridor (+2 hrs)',
          buttonLabel: 'View Forecast',
          onTap: () => notifier.setNavIndex(17),
        ),
      ];
    }

    if (role == UserRole.consumer) {
      if (!isDemo) {
          return [
            _PriorityCard(
              badgeLabel: 'MARKETPLACE',
              badgeColor: const Color(0xFF16A34A),
              title: 'Direct Farmgate Produce Ready',
              subtitle: 'Browse fresh harvests direct from local smallholder farms',
              buttonLabel: 'Browse Fresh',
              onTap: () => notifier.setNavIndex(1),
            ),
            _PriorityCard(
              badgeLabel: 'ORDERS',
              badgeColor: const Color(0xFF2563EB),
              title: '0 Active Deliveries',
              subtitle: 'Your live grocery orders & InDrive delivery tracking will appear here',
              buttonLabel: 'View Orders',
              onTap: () => notifier.setNavIndex(4),
            ),
            _PriorityCard(
              badgeLabel: 'DIRECT SAVINGS',
              badgeColor: const Color(0xFFEA580C),
              title: 'Zero Middleman Markups',
              subtitle: 'Save up to 35% on farmgate vegetables, grains, and eggs',
              buttonLabel: 'Explore Deals',
              onTap: () => notifier.setNavIndex(1),
            ),
          ];
        }
        return [
          _PriorityCard(
            badgeLabel: 'FRESH HARVEST',
            badgeColor: const Color(0xFF16A34A),
            title: 'Fresh Produce In Stock',
            subtitle: 'Mazowe tomatoes & Marondera sweet maize harvested today',
            buttonLabel: 'Browse Fresh',
            onTap: () => notifier.setNavIndex(1),
          ),
          _PriorityCard(
            badgeLabel: 'DELIVERY ETA',
            badgeColor: const Color(0xFF2563EB),
            title: 'Active Grocery Order #ORD-1002',
            subtitle: 'Driver Blessing Chisora is en route (ETA 18 mins)',
            buttonLabel: 'Track Delivery',
            onTap: () => notifier.setNavIndex(4),
          ),
          _PriorityCard(
            badgeLabel: 'FLASH SALE',
            badgeColor: const Color(0xFFEA580C),
            title: '18% Off Organic Avocado Packs',
            subtitle: 'Chipinge highland harvest discount available today',
            buttonLabel: 'View Deal',
            onTap: () => notifier.setNavIndex(1),
          ),
      ];
    }

    if (role == UserRole.buyer) {
      if (!isDemo) {
        return [
          _PriorityCard(
            badgeLabel: 'COMMODITY DESK',
            badgeColor: const Color(0xFF16A34A),
            title: 'Source Bulk Lots',
            subtitle: 'Explore bulk grain, oilseed, and pulse listings ready for intake',
            buttonLabel: 'Source Bulk Lots',
            onTap: () {
              ref.read(buyerTradeSourcingTabProvider.notifier).state = 0;
              notifier.setNavIndex(19);
            },
          ),
          _PriorityCard(
            badgeLabel: 'FORWARD DESK',
            badgeColor: const Color(0xFF2563EB),
            title: 'Forward Procurement Desk',
            subtitle: 'Issue procurement purchase orders or review forward contracts',
            buttonLabel: 'Open Trade Desk',
            onTap: () {
              ref.read(buyerTradeSourcingTabProvider.notifier).state = 1;
              notifier.setNavIndex(19);
            },
          ),
          _PriorityCard(
            badgeLabel: 'ESCROW VAULT',
            badgeColor: const Color(0xFF7C3AED),
            title: 'US\$ 0.00 in Live Escrow',
            subtitle: '3-stage smart contract custody ready for commercial disbursements',
            buttonLabel: 'Orders & Escrow',
            onTap: () {
              ref.read(buyerOrdersEscrowTabProvider.notifier).state = 1;
              notifier.setNavIndex(4);
            },
          ),
        ];
      }
      return [
        _PriorityCard(
          badgeLabel: 'BULK SUPPLY',
          badgeColor: const Color(0xFF16A34A),
          title: '3,200 MT White Maize Ready',
          subtitle: 'Masvingo grain silos reporting fresh Grade A intake',
          buttonLabel: 'Source Bulk Lots',
          onTap: () {
            ref.read(buyerTradeSourcingTabProvider.notifier).state = 0;
            notifier.setNavIndex(19);
          },
        ),
        _PriorityCard(
          badgeLabel: 'FORWARD CONTRACT',
          badgeColor: const Color(0xFF2563EB),
          title: 'Review Forward Contract FC-994',
          subtitle: '150 MT Soybeans locked at \$420/MT floor price',
          buttonLabel: 'Review Contract',
          onTap: () {
            ref.read(buyerTradeSourcingTabProvider.notifier).state = 1;
            notifier.setNavIndex(19);
          },
        ),
        _PriorityCard(
          badgeLabel: 'COMMERCIAL ESCROW',
          badgeColor: const Color(0xFF7C3AED),
          title: 'Release US\$ 14,200 Escrow',
          subtitle: 'Awaiting digital e-POD consignee confirmation',
          buttonLabel: 'Release Escrow',
          onTap: () {
            ref.read(buyerOrdersEscrowTabProvider.notifier).state = 1;
            notifier.setNavIndex(4);
          },
        ),
      ];
    }

    // Default other roles fallback cards
    return [
      _PriorityCard(
        badgeLabel: 'ACTION NEEDED',
        badgeColor: const Color(0xFF2563EB),
        title: 'Active Orders & Dispatch',
        subtitle: '1 shipment in transit via Verdi Logistics',
        buttonLabel: 'Track Shipment',
        onTap: () => notifier.setNavIndex(4),
      ),
      _PriorityCard(
        badgeLabel: 'MARKET DEMAND',
        badgeColor: const Color(0xFF16A34A),
        title: 'Fresh Produce In Stock',
        subtitle: '500kg NPK Fertilizer and Seeds ready for pickup',
        buttonLabel: 'Open Store',
        onTap: () => notifier.setNavIndex(1),
      ),
    ];
  }
}

class _PriorityCard extends StatelessWidget {
  final String badgeLabel;
  final Color badgeColor;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onTap;

  const _PriorityCard({
    required this.badgeLabel,
    required this.badgeColor,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badgeLabel,
              style: GoogleFonts.inter(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: badgeColor,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: const Color(0xFF64748B),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 30,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: badgeColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: EdgeInsets.zero,
              ),
              child: Text(
                buttonLabel,
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SECTION 2 WIDGET: QUICK ACTIONS GRID (2x2 Grid - Role Specific)
// ─────────────────────────────────────────────────────────────────────────────
class _RoleQuickActionsGrid extends ConsumerWidget {
  final UserRole role;

  const _RoleQuickActionsGrid({required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buyerSubRole = ref.watch(appStateProvider).buyerSubRole;
    final actions = _getRoleActions(role, buyerSubRole);
    final notifier = ref.read(appStateProvider.notifier);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 600;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: actions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isDesktop ? 4 : 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: isDesktop ? 2.2 : (constraints.maxWidth < 380 ? 1.5 : 1.75),
          ),
          itemBuilder: (context, i) {
            final act = actions[i];
            return Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () {
                  if (act.onCustomTap != null) {
                    act.onCustomTap!(context, ref);
                  } else {
                    notifier.setNavIndex(act.navIndex);
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: act.color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(act.icon, color: act.color, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              act.title,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              act.subtitle,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: const Color(0xFF64748B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<_QuickActionConfig> _getRoleActions(UserRole role, BuyerSubRole buyerSubRole) {
    if (role == UserRole.expert) {
      return const [
        _QuickActionConfig('Start Advisory Session', 'Agronomy & client chat', Icons.lightbulb_outline, Color(0xFF16A34A), 2),
        _QuickActionConfig('Farm Operations', 'Field ops & agronomy hub', Icons.agriculture_outlined, Color(0xFF16A34A), 11),
        _QuickActionConfig('Generate Field Report', 'Farm operations log', Icons.description_outlined, Color(0xFF2563EB), 11),
        _QuickActionConfig('Message 142 Farmers', 'Alerts & broad notices', Icons.forum_outlined, Color(0xFFF97316), 7),
      ];
    }

    if (role == UserRole.farmer) {
      return const [
        _QuickActionConfig('Start Smart Irrigation', 'Field A Maize watering', Icons.water_drop_outlined, Color(0xFF2563EB), 9),
        _QuickActionConfig('Check Produce Prices', 'Harare Mbare rates', Icons.trending_up, Color(0xFF16A34A), 19),
        _QuickActionConfig('Order Farm Inputs', 'Fertilizer & seeds', Icons.shopping_bag_outlined, Color(0xFFF97316), 1),
        _QuickActionConfig('View Weather Radar', 'Rainfall forecasts', Icons.cloud_outlined, Color(0xFF0F766E), 17),
      ];
    }

    if (role == UserRole.buyer) {
      return const [
        _QuickActionConfig('Wholesale Marketplace', 'Bulk produce sourcing', Icons.storefront_outlined, Color(0xFF16A34A), 1),
        _QuickActionConfig('Trade Intelligence', 'Forward procurement desk', Icons.work_outline, Color(0xFF2563EB), 19),
        _QuickActionConfig('Commercial Escrow', 'Secured bank settlements', Icons.shield_outlined, Color(0xFF7C3AED), 6),
        _QuickActionConfig('Sourcing Analytics', 'Supply chain & price AI', Icons.insights_outlined, Color(0xFFF97316), 3),
      ];
    }

    if (role == UserRole.consumer) {
      return const [
        _QuickActionConfig('Fresh Grocery Store', 'Farm-to-table produce', Icons.storefront_outlined, Color(0xFF16A34A), 1),
        _QuickActionConfig('Track Deliveries', 'InDrive live ETA & orders', Icons.local_shipping_outlined, Color(0xFF2563EB), 4),
        _QuickActionConfig('Direct Messenger', 'Chat with drivers & farmers', Icons.message_outlined, Color(0xFF7C3AED), 2),
        _QuickActionConfig('Household Savings', 'Grocery spending analytics', Icons.insights_outlined, Color(0xFFF97316), 3),
      ];
    }

    if (role == UserRole.transporter) {
      return [
        const _QuickActionConfig('View Active Dispatch', 'Cargo transport job', Icons.navigation_outlined, Color(0xFF16A34A), 5),
        _QuickActionConfig(
          'Update GPS Telemetry',
          'Live GPS & Route tracking',
          Icons.pin_drop_outlined,
          const Color(0xFF2563EB),
          5,
          onCustomTap: (context, ref) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TransporterTelemetryPage()),
            );
          },
        ),
        const _QuickActionConfig('Check Driver Wallet', 'Freight payouts & earnings', Icons.account_balance_wallet_outlined, Color(0xFF7C3AED), 16),
        const _QuickActionConfig('Fleet Cargo Loads', 'Available freight loads', Icons.local_shipping_outlined, Color(0xFFF97316), 5),
      ];
    }


    if (role == UserRole.government) {
      return [
        _QuickActionConfig(
          'Approve E-Vouchers',
          'Smallholder subsidies',
          Icons.confirmation_number_outlined,
          const Color(0xFF16A34A),
          18,
          onCustomTap: (context, ref) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GovernmentPage(initialTab: 1)),
            );
          },
        ),
        _QuickActionConfig(
          'Dams & Water Levels',
          'Irrigation telemetry',
          Icons.waves_outlined,
          const Color(0xFF2563EB),
          18,
          onCustomTap: (context, ref) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GovernmentPage(initialTab: 0)),
            );
          },
        ),
        _QuickActionConfig(
          'ePhyto Clearances',
          'Export certifications',
          Icons.verified_outlined,
          const Color(0xFF7C3AED),
          18,
          onCustomTap: (context, ref) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GovernmentPage(initialTab: 2)),
            );
          },
        ),
        _QuickActionConfig(
          'National Grain Quotas',
          'Strategic GMB reserves',
          Icons.account_balance_outlined,
          const Color(0xFFF97316),
          18,
          onCustomTap: (context, ref) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GovernmentPage(initialTab: 0)),
            );
          },
        ),
      ];
    }

    if (role == UserRole.admin) {
      return [
        const _QuickActionConfig('Admin Command Center', 'System control panel', Icons.admin_panel_settings_outlined, Color(0xFFDC2626), 23),
        _QuickActionConfig(
          'System Health Status',
          'Microservice status',
          Icons.memory_outlined,
          const Color(0xFF2563EB),
          23,
          onCustomTap: (context, ref) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AdminSystemHealthPage(),
              ),
            );
          },
        ),
        _QuickActionConfig(
          'Manage User Roles',
          'RBAC configuration',
          Icons.group_outlined,
          const Color(0xFF16A34A),
          23,
          onCustomTap: (context, ref) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AdminDashboardPage(
                  initialSubPageTitle: 'KYC User Directory & Sovereign Privilege Manager',
                  initialSubPageWidget: UserIdentityControlPage(),
                ),
              ),
            );
          },
        ),
        const _QuickActionConfig('Platform Metrics', 'Yield & revenue analytics', Icons.insights_outlined, Color(0xFF7C3AED), 3),
      ];
    }

    // Default fallback
    return const [
      _QuickActionConfig('Marketplace Store', 'Buy & sell produce', Icons.storefront_outlined, Color(0xFF16A34A), 1),
      _QuickActionConfig('AI Voice Assistant', 'Hands-free voice AI', Icons.record_voice_over_outlined, Color(0xFF2563EB), 2),
      _QuickActionConfig('Farm Performance', 'Analytics dashboard', Icons.insights_outlined, Color(0xFF7C3AED), 3),
      _QuickActionConfig('Help & Settings', 'Preferences', Icons.settings_outlined, Color(0xFFF97316), 21),
    ];
  }
}

class _QuickActionConfig {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final int navIndex;
  final void Function(BuildContext context, WidgetRef ref)? onCustomTap;

  const _QuickActionConfig(this.title, this.subtitle, this.icon, this.color, this.navIndex, {this.onCustomTap});
}

// ─────────────────────────────────────────────────────────────────────────────
// SECTION 3 WIDGET: COLLAPSIBLE ACCORDION TILE
// ─────────────────────────────────────────────────────────────────────────────
class _AccordionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final bool isExpanded;
  final VoidCallback onToggle;
  final String actionButtonLabel;
  final VoidCallback onAction;
  final Widget child;

  const _AccordionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.isExpanded,
    required this.onToggle,
    required this.actionButtonLabel,
    required this.onAction,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: iconColor.withOpacity(0.12),
                    child: Icon(icon, size: 18, color: iconColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          subtitle,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: const Color(0xFF64748B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: onAction,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: iconColor),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      actionButtonLabel,
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: iconColor),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: const Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              child: child,
            ),
        ],
      ),
    );
  }
}

